# GENERADOR DE LA MÚSICA DE HIELO FINO
# HECHO POR CLAUDE (ANTHROPIC). LA MÚSICA SE CREA CON CÓDIGO: NO HAY DERECHOS DE AUTOR DE TERCEROS.
# USO: python3 herramientas/generar_musica.py
# NECESITA numpy. SI HAY ffmpeg INSTALADO, LA GUARDA COMO .ogg (LO QUE USA EL JUEGO)
#
# QUÉ HACE: UN PAD SUAVE QUE CAMBIA DE ACORDE CADA 12 SEGUNDOS Y POCAS NOTAS DE PIANO SUELTAS
# (ESCALA PENTATÓNICA, PARA QUE NUNCA CHOQUEN), CON MUCHO AIRE ENTRE ELLAS.
# DURA CASI 5 MINUTOS Y ENCAJA SIN CORTE AL REPETIRSE: LA REVERBERACIÓN SE CALCULA EN CÍRCULO.

import os
import shutil
import subprocess
import wave

import numpy as np

SR = 24000
ACORDE = 12.0                      # SEGUNDOS POR ACORDE
CARPETA = os.path.join(os.path.dirname(__file__), "..", "musica")
rng = np.random.default_rng(7)

# ACORDES COMO NOTAS MIDI (GRAVE A AGUDO)
AM7 = [45, 52, 55, 60]
FMAJ7 = [41, 48, 52, 57]
CMAJ7 = [48, 55, 59, 64]
G6 = [43, 50, 59, 64]
DM7 = [50, 57, 60, 65]
EM7 = [52, 59, 62, 67]
PROGRESION = [AM7, FMAJ7, CMAJ7, G6,
              AM7, FMAJ7, DM7, EM7,
              FMAJ7, CMAJ7, G6, AM7,
              DM7, FMAJ7, EM7, CMAJ7,
              AM7, DM7, FMAJ7, G6,
              FMAJ7, EM7, DM7, AM7]      # 24 ACORDES; EL ÚLTIMO VUELVE SUAVE AL PRIMERO

N = int(SR * ACORDE * len(PROGRESION))
izq = np.zeros(N)
der = np.zeros(N)


def frecuencia(midi):
    return 440.0 * 2.0 ** ((midi - 69) / 12.0)


def poner(sen, inicio, pan):
    """SUMA UNA NOTA EN EL BUFFER; SI SE PASA DEL FINAL, DA LA VUELTA AL PRINCIPIO."""
    pos = (int(inicio * SR) + np.arange(len(sen))) % N
    izq[pos] += sen * (1.0 - pan) * 0.5
    der[pos] += sen * (1.0 + pan) * 0.5


def piano(midi, inicio, vel, pan):
    f = frecuencia(midi)
    dur = 10.0
    t = np.arange(int(dur * SR)) / SR
    tau = 4.2 * (60.0 / midi) ** 0.8          # LAS GRAVES SUENAN MÁS TIEMPO
    sen = np.zeros_like(t)
    for k in range(1, 5):
        inarm = 1.0 + 0.0004 * k * k          # UN POCO DESAFINADO, COMO CUERDA REAL
        amp = 1.0 / k ** 1.7
        caida = np.exp(-t / (tau / k ** 0.7))
        sen += amp * np.sin(2 * np.pi * f * k * inarm * t) * caida
    sen *= 1.0 - np.exp(-t / 0.006)           # ATAQUE SUAVE
    sen *= np.clip((dur - t) / 1.2, 0.0, 1.0)  # SE APAGA SIN CLIC
    poner(sen * vel * 0.12, inicio, pan)


def pad(midi, inicio, pan):
    f = frecuencia(midi)
    dur = ACORDE + 6.0
    t = np.arange(int(dur * SR)) / SR
    sube = np.clip(t / 4.0, 0, 1)
    baja = np.clip((dur - t) / 4.0, 0, 1)
    env = (sube * sube * (3 - 2 * sube)) * (baja * baja * (3 - 2 * baja))
    lento = 1.0 + 0.1 * np.sin(2 * np.pi * 0.08 * t + midi)   # RESPIRA DESPACIO
    sen = (np.sin(2 * np.pi * f * t)
           + 0.5 * np.sin(2 * np.pi * f * 1.004 * t + 1.3)
           + 0.25 * np.sin(2 * np.pi * f * 2 * t))
    poner(sen * env * lento * 0.032, inicio - 3.0, pan)


# ---------- COMPOSICIÓN ----------
pentatonica = [m for m in range(60, 80) if m % 12 in (9, 0, 2, 4, 7)]   # LA MENOR PENTATÓNICA
idx = len(pentatonica) // 2

for i, acorde in enumerate(PROGRESION):
    t0 = i * ACORDE
    for j, nota in enumerate(acorde):
        pad(nota, t0, pan=(-0.3, -0.1, 0.1, 0.3)[j])
    # NOTAS DE PIANO SUELTAS: POCAS, CON AIRE ENTRE ELLAS
    cuantas = 0 if rng.random() < 0.2 else int(rng.integers(2, 4))
    momentos = sorted(rng.choice(np.arange(1.0, 10.5, 1.5), size=cuantas, replace=False)) if cuantas else []
    for m in momentos:
        idx = int(np.clip(idx + rng.choice([-2, -1, -1, 0, 1, 1, 2]), 0, len(pentatonica) - 1))
        piano(pentatonica[idx], t0 + float(m), vel=float(rng.uniform(0.35, 0.7)), pan=float(rng.uniform(-0.4, 0.4)))
    # UN BAJO MUY SUAVE AL EMPEZAR CADA ACORDE
    piano(acorde[0] + 12, t0, vel=0.3, pan=0.0)

# ---------- REVERBERACIÓN Y FILTRO (EN CÍRCULO PARA QUE ENCAJE AL REPETIRSE) ----------
freqs = np.fft.rfftfreq(N, 1.0 / SR)
pasa_bajos = 1.0 / (1.0 + (freqs / 4200.0) ** 2)          # QUITA LO ÁSPERO
pasa_altos = 1.0 - 1.0 / (1.0 + (freqs / 45.0) ** 2)      # QUITA RETUMBOS


def reverb(canal, semilla):
    r = np.random.default_rng(semilla)
    n_ir = int(SR * 3.5)
    t = np.arange(n_ir) / SR
    ir = r.standard_normal(n_ir) * np.exp(-t / 1.1)
    ir[: int(0.02 * SR)] *= np.linspace(0, 1, int(0.02 * SR))
    ir /= np.sqrt(np.sum(ir ** 2))
    espectro_ir = np.fft.rfft(ir, N)
    espectro = np.fft.rfft(canal)
    mezcla = espectro * (0.75 + 0.55 * espectro_ir)
    return np.fft.irfft(mezcla * pasa_bajos * pasa_altos, N)


izq = reverb(izq, 1)
der = reverb(der, 2)
pico = max(np.abs(izq).max(), np.abs(der).max())
izq = izq / pico * 0.6
der = der / pico * 0.6

# ---------- GUARDAR ----------
os.makedirs(CARPETA, exist_ok=True)
estereo = np.stack([izq, der], axis=1)
datos = (estereo * 32767).astype("<i2").tobytes()
ruta_wav = os.path.join(CARPETA, "calma.wav")
with wave.open(ruta_wav, "wb") as w:
    w.setnchannels(2)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(datos)

if shutil.which("ffmpeg"):
    ruta_ogg = os.path.join(CARPETA, "calma.ogg")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", ruta_wav,
                    "-c:a", "libvorbis", "-q:a", "3", ruta_ogg], check=True)
    os.remove(ruta_wav)
    print("listo:", ruta_ogg)
else:
    print("listo:", ruta_wav, "(instala ffmpeg si quieres .ogg, que pesa mucho menos)")
