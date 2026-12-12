"""
BIXBY - internetsiz (offlayn) ovoz yordamchisi.

Mikrofonni doim tinglab turadi (hammasi shu kompyuterning o'zida, internet kerak emas).
"Bixby" (yoki 'yangi soz' papkasidagi boshqa uyg'otuvchi so'z) desangiz, ekranda belgi chiqadi
va keyingi gapingiz buyruq sifatida Yordamchi.ps1 ga uzatiladi:

    "Bixby"  ... signal ...  "och paint"
    "Bixby, yop chrome"

Kerak: yonida 'model' papkasi (Vosk o'zbekcha modeli) va 'yangi soz' papkasi.
Yordamchi.ps1 ishlab turishi kerak (buyruqlarni u bajaradi).

Buyruqlar:   Bixby.exe             -> ishga tushadi
             Bixby.exe --minimized -> yig'ilgan holda (kompyuter yoqilganda shunday ochiladi)
"""
import json
import os
import queue
import re
import subprocess
import sys
import threading
import time
import urllib.request

FROZEN = getattr(sys, "frozen", False)
APP_DIR = os.path.dirname(sys.executable) if FROZEN else os.path.dirname(os.path.abspath(__file__))
APPDATA = os.environ.get("APPDATA", APP_DIR)
LINK_FILE = os.path.join(APPDATA, "Yordamchi.link.json")
ARM_SECONDS = 8.0
SAMPLE_RATE = 16000
BLOCK = 4000          # 0.25 soniya

DEFAULT_WAKE = ["bixby", "bixbi", "biksbi", "biksby", "bigsbi", "bikspi", "byxby", "bxby", "bixbe",
                "бикс би", "биксби", "бигсби", "neo", "neyo", "nio", "nayo", "нео", "нэо", "нио"]

# ---------------------------------------------------------------- matn yordamchilari
CYR = {"а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "е": "e", "ё": "yo", "ж": "j", "з": "z",
       "и": "i", "й": "y", "к": "k", "л": "l", "м": "m", "н": "n", "о": "o", "п": "p", "р": "r",
       "с": "s", "т": "t", "у": "u", "ф": "f", "х": "x", "ц": "ts", "ч": "ch", "ш": "sh", "щ": "sh",
       "ъ": "", "ы": "i", "ь": "", "э": "e", "ю": "yu", "я": "ya", "ў": "o", "қ": "q", "ғ": "g", "ҳ": "h"}


def translit(text):
    return "".join(CYR.get(c, c) for c in text.lower())


def norm(text):
    t = translit(text)
    t = re.sub(r"[.,!?;:\"'`\u2019\u02bb\u2018\-]", " ", t)
    return re.sub(r"\s+", " ", t).strip()


def lev(a, b):
    prev = list(range(len(b) + 1))
    for i in range(1, len(a) + 1):
        cur = [i] + [0] * len(b)
        for j in range(1, len(b) + 1):
            cur[j] = min(cur[j - 1] + 1, prev[j] + 1, prev[j - 1] + (a[i - 1] != b[j - 1]))
        prev = cur
    return prev[len(b)]


def vocab_dir():
    for base in (APP_DIR, os.path.dirname(APP_DIR)):
        d = os.path.join(base, "yangi soz")
        if os.path.isdir(d):
            return d
    return None


def load_wake_words(directory=None):
    """'yangi soz' papkasidagi 'uygotuvchi: ...' qatorlaridan o'qiydi."""
    directory = directory or vocab_dir()
    words = []
    if directory:
        try:
            for fn in sorted(os.listdir(directory)):
                if not fn.lower().endswith(".txt"):
                    continue
                with open(os.path.join(directory, fn), encoding="utf-8-sig") as f:
                    for line in f:
                        m = re.match(r"^\s*uygotuvchi\s*:(.*)$", line, re.I)
                        if m:
                            words += [w.strip() for w in re.split(r"[,;]", m.group(1)) if w.strip()]
        except Exception:
            pass
    return words or list(DEFAULT_WAKE)


class Brain:
    """Uyg'otuvchi so'zni ushlaydi va keyingi gapni buyruq deb ajratadi."""

    def __init__(self, wake_words, clock=time.time):
        self.clock = clock
        self.armed_until = 0.0
        self.set_wake(wake_words)

    def set_wake(self, words):
        self.wake = {norm(w).replace(" ", "") for w in words if norm(w)}

    def is_wake(self, token):
        if token in self.wake:
            return True
        return len(token) >= 5 and any(len(w) >= 5 and abs(len(w) - len(token)) <= 1 and lev(w, token) <= 1
                                       for w in self.wake)

    def split(self, text):
        """Gap uyg'otuvchi so'z bilan boshlansa, qolgan qismini qaytaradi; bo'lmasa None."""
        raw = text.split()
        toks = [norm(t).replace(" ", "") for t in raw]
        if toks and self.is_wake(toks[0]):
            return " ".join(raw[1:])
        if len(toks) > 1 and self.is_wake(toks[0] + toks[1]):
            return " ".join(raw[2:])
        return None

    def feed(self, text):
        now = self.clock()
        if self.armed_until and now < self.armed_until:      # "Bixby" degan edingiz: bu gap buyruq
            self.armed_until = 0.0
            rest = self.split(text)
            cmd = text if rest is None else rest
            return ("command", cmd.strip()) if cmd.strip() else ("ignore", "")
        self.armed_until = 0.0
        rest = self.split(text)
        if rest is None:
            return ("ignore", "")                             # chaqirilmagan: e'tibor bermaydi
        if rest.strip():
            return ("command", rest.strip())                  # "Bixby, och paint"
        self.armed_until = now + ARM_SECONDS
        return ("arm", "")


# ---------------------------------------------------------------- Yordamchi bilan aloqa
def send_to_yordamchi(text):
    try:
        with open(LINK_FILE, encoding="utf-8-sig") as f:
            link = json.load(f)
    except Exception:
        return "Yordamchi ishlamayapti (avval Yordamchi.bat ni ishga tushiring)."
    try:
        req = urllib.request.Request(
            "http://localhost:%s/cmd" % link["port"],
            data=json.dumps({"alts": [text]}).encode("utf-8"),
            headers={"Content-Type": "application/json", "X-Token": link["token"]})
        with urllib.request.urlopen(req, timeout=100) as r:
            return json.loads(r.read().decode("utf-8")).get("reply", "")
    except Exception as e:
        return "Yordamchi javob bermadi: %s" % e


# ---------------------------------------------------------------- Mikrofon va Vosk
def find_model():
    for base in (APP_DIR, os.path.dirname(APP_DIR)):
        try:
            names = ["model"] + sorted(d for d in os.listdir(base) if d.startswith("vosk-model"))
        except OSError:
            continue
        for n in names:
            p = os.path.join(base, n)
            if os.path.isdir(os.path.join(p, "am")) or os.path.isdir(os.path.join(p, "conf")):
                return p
    return None


def listen_loop(model_path, out_q, stop):
    try:
        import sounddevice as sd
        from vosk import KaldiRecognizer, Model, SetLogLevel
        SetLogLevel(-1)
        out_q.put(("status", "Model yuklanmoqda (bir necha soniya)..."))
        rec = KaldiRecognizer(Model(model_path), SAMPLE_RATE)
        out_q.put(("status", "Tinglayapman. \"Bixby\" deng."))
        with sd.RawInputStream(samplerate=SAMPLE_RATE, blocksize=BLOCK, dtype="int16", channels=1) as stream:
            while not stop.is_set():
                data, _ = stream.read(BLOCK)
                if rec.AcceptWaveform(bytes(data)):
                    text = json.loads(rec.Result()).get("text", "").strip()
                    if text:
                        out_q.put(("heard", text))
    except Exception as e:
        out_q.put(("error", "Mikrofon/model xatosi: %s" % e))


# ---------------------------------------------------------------- Kompyuter yoqilganda ishga tushish
def startup_lnk():
    return os.path.join(APPDATA, r"Microsoft\Windows\Start Menu\Programs\Startup", "Bixby.lnk")


def set_startup(on):
    lnk = startup_lnk()
    if on and FROZEN:
        ps = ("$s=(New-Object -ComObject WScript.Shell).CreateShortcut('%s');$s.TargetPath='%s';"
              "$s.Arguments='--minimized';$s.WorkingDirectory='%s';$s.WindowStyle=7;$s.Save()" % (lnk, sys.executable, APP_DIR))
        subprocess.run(["powershell", "-NoProfile", "-Command", ps], capture_output=True, creationflags=0x08000000)
    elif not on and os.path.exists(lnk):
        os.remove(lnk)


def single_instance():
    try:
        import ctypes
        handle = ctypes.windll.kernel32.CreateMutexW(None, False, "Local\\BixbyOfflineApp")
        if ctypes.windll.kernel32.GetLastError() == 183:      # ERROR_ALREADY_EXISTS
            return False
        single_instance.handle = handle
    except Exception:
        pass
    return True


def beep():
    def run():
        try:
            import winsound
            winsound.Beep(880, 120)
        except Exception:
            pass
    threading.Thread(target=run, daemon=True).start()


# ---------------------------------------------------------------- Oyna
def main():
    import tkinter as tk

    if not single_instance():
        return
    model_path = find_model()
    q = queue.Queue()
    stop = threading.Event()
    brain = Brain(load_wake_words())

    root = tk.Tk()
    root.title("Bixby (internetsiz)")
    root.geometry("460x330")
    status = tk.StringVar(value="Boshlanmoqda...")
    tk.Label(root, textvariable=status, anchor="w", font=("Segoe UI", 10, "bold")).pack(fill="x", padx=8, pady=(8, 2))
    log = tk.Text(root, height=10, state="disabled", font=("Segoe UI", 10), wrap="word")
    log.pack(fill="both", expand=True, padx=8, pady=4)
    show_all = tk.BooleanVar(value=False)
    tk.Checkbutton(root, text="Eshitilgan hamma so'zni ko'rsat (sozlash uchun: Bixby qanday yozilishini ko'rasiz)",
                   variable=show_all, anchor="w", wraplength=430, justify="left").pack(fill="x", padx=8)
    auto = tk.BooleanVar(value=os.path.exists(startup_lnk()))

    def on_auto():
        try:
            set_startup(auto.get())
        except Exception as e:
            write("Xato: %s" % e)

    tk.Checkbutton(root, text="Kompyuter yoqilganda o'zi ishga tushsin", variable=auto, command=on_auto,
                   anchor="w").pack(fill="x", padx=8)
    tk.Button(root, text="Chiqish (mikrofon o'chadi)", command=lambda: quit_app()).pack(pady=6)

    # Bixby chaqirilganda chiqadigan belgi
    ov = tk.Toplevel(root)
    ov.withdraw()
    ov.overrideredirect(True)
    ov.attributes("-topmost", True)
    ov.configure(bg="#0f172a")
    ov_label = tk.Label(ov, text="", fg="white", bg="#0f172a", font=("Segoe UI", 16), padx=24, pady=14)
    ov_label.pack()
    ov_timer = [None]

    def overlay(text, ms=3500):
        ov_label.config(text=text)
        ov.update_idletasks()
        x = (ov.winfo_screenwidth() - ov.winfo_reqwidth()) // 2
        y = ov.winfo_screenheight() - 190
        ov.geometry("+%d+%d" % (x, y))
        ov.deiconify()
        ov.lift()
        if ov_timer[0]:
            root.after_cancel(ov_timer[0])
        ov_timer[0] = root.after(ms, ov.withdraw)

    def write(text):
        log.config(state="normal")
        log.insert("end", text + "\n")
        log.see("end")
        log.config(state="disabled")

    def run_command(cmd):
        reply = send_to_yordamchi(cmd)
        q.put(("reply", (cmd, reply)))

    def on_heard(text):
        if show_all.get():
            write("eshitildi: " + text)
        action, payload = brain.feed(text)
        if action == "arm":
            beep()
            overlay("Bixby: eshitaman...", 8000)
            write("Bixby chaqirildi")
        elif action == "command":
            beep()
            overlay("» " + payload, 3000)
            write("Siz: " + payload)
            threading.Thread(target=run_command, args=(payload,), daemon=True).start()

    ticks = [0]

    def poll():
        try:
            while True:
                kind, val = q.get_nowait()
                if kind == "status":
                    status.set(val)
                elif kind == "error":
                    status.set("Xato")
                    write(val)
                elif kind == "heard":
                    on_heard(val)
                elif kind == "reply":
                    cmd, reply = val
                    write("Yordamchi: " + reply)
                    overlay(reply.split("\n")[0][:80], 4000)
        except queue.Empty:
            pass
        ticks[0] += 1
        if ticks[0] % 100 == 0:                      # har 10 soniyada so'zlar papkasini qayta o'qiydi
            brain.set_wake(load_wake_words())
        root.after(100, poll)

    def quit_app():
        stop.set()
        root.destroy()

    root.protocol("WM_DELETE_WINDOW", root.iconify)   # X tugmasi yopmaydi, yig'adi (mikrofon ishlashda davom etadi)

    if not model_path:
        status.set("Model topilmadi")
        write("'model' papkasi topilmadi. Vosk o'zbekcha modelini (vosk-model-small-uz-0.22) "
              "'model' nomi bilan Bixby.exe yoniga qo'ying.")
    else:
        threading.Thread(target=listen_loop, args=(model_path, q, stop), daemon=True).start()
    if "--minimized" in sys.argv:
        root.iconify()
    poll()
    root.mainloop()


if __name__ == "__main__":
    main()
