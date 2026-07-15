"""
generate_audio.py
─────────────────────────────────────────────
Generates all Tamil letter pronunciation MP3 files
for the TraceNest Flutter app using Google Text-to-Speech (gTTS).

Output: d:/TraceNest/assets/audio/*.mp3

Run with:
    pip install gtts
    python generate_audio.py
"""

from gtts import gTTS
from pathlib import Path
import time

# ── Output directory ────────────────────────────────────────────────────
OUTPUT_DIR = Path("d:/TraceNest/assets/audio")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

# ── Tamil letter data ────────────────────────────────────────────────────
# Each entry: (filename, tamil_text_to_speak)
# The Tamil text is what gTTS will pronounce — the actual Tamil character
# spoken naturally produces the correct phoneme.
LETTERS = [
    ("a",   "அ"),
    ("aa",  "ஆ"),
    ("i",   "இ"),
    ("ii",  "ஈ"),
    ("u",   "உ"),
    ("uu",  "ஊ"),
    ("e",   "எ"),
    ("ee",  "ஏ"),
    ("ai",  "ஐ"),
    ("o",   "ஒ"),
    ("oo",  "ஓ"),
    ("au",  "ஔ"),
    ("k",   "க்"),
    ("ng",  "ங்"),
    ("c",   "ச்"),
    ("ny",  "ஞ்"),
    ("t",   "ட்"),
    ("nn",  "ண்"),
    ("th",  "த்"),
    ("n",   "ந்"),
    ("p",   "ப்"),
    ("m",   "ம்"),
    ("y",   "ய்"),
    ("r",   "ர்"),
    ("l",   "ல்"),
    ("v",   "வ்"),
    ("z",   "ழ்"),
    ("ll",  "ள்"),
    ("rr",  "ற்"),
    ("n2",  "ன்"),
]

# ── Sound effects (English phrases read as Tamil TTS – decent fallback) ──
# For real SFX, replace these files with actual audio clips.
EFFECTS = [
    ("success",     "சிறப்பாக செய்தாய்"),   # "Great job!"
    ("celebration", "வாழ்த்துக்கள்"),         # "Congratulations!"
    ("tap",         "சரி"),                    # Short "OK" tap cue
]

def generate(filename: str, text: str, lang: str = "ta") -> None:
    out_path = OUTPUT_DIR / f"{filename}.mp3"
    print(f"  Generating {out_path.name}  →  {text} ...", end=" ")
    try:
        tts = gTTS(text=text, lang=lang, slow=False)
        tts.save(str(out_path))
        size_kb = out_path.stat().st_size // 1024
        print(f"✓  ({size_kb} KB)")
    except Exception as e:
        print(f"✗  ERROR: {e}")

def main():
    print("=" * 55)
    print("  TraceNest – Tamil Audio Generator")
    print("  Using: gTTS (Google Text-to-Speech)")
    print(f"  Output: {OUTPUT_DIR}")
    print("=" * 55)

    # ── Letter pronunciations ────────────────────────────────────────────
    print("\n📢 Generating letter pronunciations …\n")
    for filename, tamil in LETTERS:
        generate(filename, tamil, lang="ta")
        time.sleep(0.4)   # small delay to be polite to Google's API

    # ── Sound effects ────────────────────────────────────────────────────
    print("\n🔔 Generating sound effect audio …\n")
    for filename, text in EFFECTS:
        generate(filename, text, lang="ta")
        time.sleep(0.4)

    # ── Word pronunciations ──────────────────────────────────────────────
    print("\n📗 Generating word pronunciations …\n")
    WORDS = [
        ("amma",  "அம்மா"),   # Mother
        ("appa",  "அப்பா"),   # Father
        ("veedu", "வீடு"),    # House
        ("maram", "மரம்"),    # Tree
    ]
    for filename, tamil in WORDS:
        generate(filename, tamil, lang="ta")
        time.sleep(0.4)

    # ── Summary ─────────────────────────────────────────────────────────
    generated = list(OUTPUT_DIR.glob("*.mp3"))
    print("\n" + "=" * 55)
    print(f"  ✅  Done! {len(generated)} MP3 files saved to:")
    print(f"      {OUTPUT_DIR}")
    print("=" * 55)
    print("\nNext step: run  flutter pub get  then  flutter run")

if __name__ == "__main__":
    main()
