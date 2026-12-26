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
    "This is Redcell.",
    "A spreadsheet, written in Blood.",
    "Give it a million formulas.",
    "Don't blink.",
    "Done. Five hundredths of a second.",
    "Now, change one cell.",
    "Two formulas run.",
    "The rest of the million stay still.",
    "A hundred and seventy-five functions. They do what they say.",
    "Your files stay yours.",
    "And when a format can't keep something, it tells you.",
    "Your agents can use it too.",
    "This is not a mockup.",
    "Change one number, and everything follows.",
    "Redcell.",
    "Free. Open source.",
    "Written in Blood.",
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
