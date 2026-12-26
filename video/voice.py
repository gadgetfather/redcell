"""Speaks the film's narration, one WAV file a line: python3 video/voice.py MODEL_DIR [speaker]

MODEL_DIR is sherpa-onnx-supertonic-3-tts-int8-2026-05-11, unpacked from the tts-models release of
github.com/k2-fsa/sherpa-onnx. Needs ffmpeg, and `pip install sherpa-onnx numpy soundfile`.
"""
import pathlib
import subprocess
import sys
import tempfile

import numpy as np
import sherpa_onnx
import soundfile

LINES = [
    "This is a Numbers file.",
    "A hundred thousand rows.",
    "Let's open it.",
    "That was Redcell.",
    "That was Numbers, on home ground.",
    "Redcell needs less than half the time.",
    "Now the same rows, from Excel.",
    "About half a second.",
    "Apple Numbers converts it first.",
    "To be fair, it also does more.",
    "There it is.",
    "This is a cell.",
    "It holds a number,",
    "or a formula.",
    "Here are a million formulas.",
    "Don't blink.",
    "You blinked.",
    "That was all of them, in five hundredths of a second.",
    "So let's change just one number.",
    "Two formulas needed it.",
    "Only two ran.",
    "The rest never moved.",
    "Your files don't have to change.",
    "Excel.",
    "CSV.",
    "Even Numbers.",
    "The functions are the ones you know.",
    "And if something won't fit, it says so.",
    "Charts.",
    "Pivot tables.",
    "Filters.",
    "Highlights.",
    "All in nine megabytes.",
    "And your agent can skip the window.",
    "It sends the edit, and you see it land.",
    "Next, pivots by month, and more kinds of charts.",
    "Later, collaboration, and macros.",
    "Redcell.",
    "Fast for you.",
    "Native to your agent.",
    "Free, and open source.",
    "Download it for your Mac.",
]
# A little weight in the low end, and an even level.
FINISH = (
    "highpass=f=50,equalizer=f=110:t=q:w=0.9:g=2,"
    "acompressor=threshold=-20dB:ratio=2.5:attack=8:release=140:makeup=2"
)


def load(model):
    parts = sherpa_onnx.OfflineTtsSupertonicModelConfig(
        duration_predictor=f"{model}/duration_predictor.int8.onnx",
        text_encoder=f"{model}/text_encoder.int8.onnx",
        vector_estimator=f"{model}/vector_estimator.int8.onnx",
        vocoder=f"{model}/vocoder.int8.onnx",
        tts_json=f"{model}/tts.json",
        unicode_indexer=f"{model}/unicode_indexer.bin",
        voice_style=f"{model}/voice.bin",
    )
    config = sherpa_onnx.OfflineTtsModelConfig(supertonic=parts, num_threads=2)
    return sherpa_onnx.OfflineTts(sherpa_onnx.OfflineTtsConfig(model=config))


def speak(tts, text, speaker):
    how = sherpa_onnx.GenerationConfig()
    how.sid, how.speed, how.num_steps, how.extra = speaker, 0.93, 16, {"lang": "en"}
    said = tts.generate(text, how)
    samples, rate = np.array(said.samples, "float32"), said.sample_rate
    # The model pads each line with silence; the film sets its own pauses.
    loud = np.where(abs(samples) > 0.01)[0]
    return samples[max(0, loud[0] - rate // 25) : loud[-1] + rate // 8], rate


def main():
    speaker = int(sys.argv[2]) if len(sys.argv) > 2 else 6
    out = pathlib.Path(__file__).parent / "assets" / "voice"
    out.mkdir(parents=True, exist_ok=True)
    tts = load(sys.argv[1])
    with tempfile.TemporaryDirectory() as scratch:
        for i, text in enumerate(LINES):
            raw = f"{scratch}/{i}.wav"
            soundfile.write(raw, *speak(tts, text, speaker))
            subprocess.run(
                ["ffmpeg", "-loglevel", "error", "-y", "-i", raw, "-af", FINISH]
                + ["-ar", "48000", "-ac", "1", "-c:a", "pcm_s16le", str(out / f"{i}.wav")],
                check=True,
            )


main()
