# IA offline en un pendrive (KoboldCpp)

Una IA que funciona **sin internet**, desde un pendrive, en cualquier PC con Windows 10/11. No se instala nada: la IA se ejecuta en el ordenador donde enchufas el pendrive (su gráfica, su RAM y su procesador) y el pendrive solo guarda los archivos.

Este repositorio **no contiene los modelos** (pesan unos 44 GB). Contiene el kit: menú, configuraciones, detector de PC y un script que descarga todo de las fuentes oficiales y **verifica el SHA256** de cada archivo.

## Uso rápido

1. Descarga este repositorio (botón verde **Code > Download ZIP**, o la Release) y copia **el contenido** de la carpeta (no la carpeta en sí) a la **raíz de un pendrive exFAT**, de modo que `MENU.bat` quede en `E:\MENU.bat` (ver más abajo cómo prepararlo). El zip de la Release ya viene sin carpeta contenedora.
2. Doble clic en `DESCARGAR_TODO.bat`. Baja KoboldCpp y los 5 modelos (unos 44 GB) y comprueba los hashes. Solo hace falta internet este paso.
3. Doble clic en `COMPROBAR_PC.bat`: te dice qué gráfica y RAM tiene el PC y qué modelo conviene.
4. Doble clic en `MENU.bat` y elige el modelo. La primera carga puede tardar varios minutos desde un pendrive.
5. Se abre el chat en http://localhost:5001. Para cerrar, cierra la ventana negra de KoboldCpp.

Si Windows muestra "Windows protegió su PC": *Más información > Ejecutar de todas formas*.

Para bajar solo un modelo: `DESCARGAR_TODO.bat qwen4b` (nombres: `kobold gemma gptoss qwen9b nemotron qwen4b`).

## Qué modelo para qué PC

Lo que manda es la VRAM de la gráfica. Sin gráfica dedicada, manda la RAM.

| Opción del menú | Modelo | Archivo | Para qué sirve |
|---|---|---|---|
| 1 | Gemma 4 26B A4B | 16,9 GB | El mejor general (chat, redactar, resumir) |
| 2 | GPT OSS 20B | 12,1 GB | Programar y razonar |
| 3 | Qwen3.5 9B | 5,7 GB | General y rápido |
| 4 | Nemotron 3.5 Bolt E4B | 6,2 GB | Chat rápido en PCs normales |
| 5 | Qwen3.5 4B (CPU) | 2,7 GB | PCs flojos o sin gráfica |

| Tipo de PC | Recomendado | Preset |
|---|---|---|
| NVIDIA 16 GB o más | Gemma 4 26B A4B, GPT OSS 20B | CUDA |
| NVIDIA 12 GB | Qwen3.5 9B (GPT OSS más lento, usa RAM) | CUDA |
| NVIDIA 8 GB | Qwen3.5 9B, Nemotron | CUDA |
| NVIDIA 4-6 GB | Nemotron, Qwen3.5 4B | CUDA |
| AMD Radeon / Intel Arc | Igual según VRAM, algo más lento | Vulkan (opción 6 del menú) |
| Sin gráfica, 16 GB de RAM o más | Qwen3.5 4B | CPU |
| Sin gráfica, 8 GB de RAM | Qwen3.5 4B con contexto 4096 | CPU |

Gemma 4 26B A4B es un modelo MoE: si no cabe entero en la gráfica usa la RAM para el resto y sigue siendo usable (conviene 32 GB o más de RAM).

Contexto recomendado: 16384 con gráfica de 16 GB o más, 8192 con 8-12 GB, 4096 sin gráfica.

## Cómo hacer el mismo pendrive, paso a paso

Necesitas un pendrive de **64 GB o más** (mejor USB 3.0 o superior) y unos 44 GB libres.

### 1. Formatear en exFAT
FAT32 no admite archivos de más de 4 GB y los modelos pesan más. **Esto borra todo el pendrive.**
Explorador de archivos > clic derecho en el pendrive > Formatear > sistema de archivos **exFAT**, formato rápido.

Comprobación: `DESCARGAR_TODO.bat` se niega a continuar si la unidad es FAT32.

### 2. Copiar el kit
Copia el contenido de este repositorio a la **raíz** del pendrive (que `MENU.bat` quede en `E:\MENU.bat`, no en una subcarpeta).

### 3. Descargar KoboldCpp y los modelos
Ejecuta `DESCARGAR_TODO.bat`. Si prefieres hacerlo a mano, estas son las fuentes exactas (archivo, repositorio y SHA256 también en [SHA256SUMS.txt](SHA256SUMS.txt)):

| Archivo | Fuente | SHA256 |
|---|---|---|
| `koboldcpp.exe` (v1.126.2), a la raíz | [LostRuins/koboldcpp, release v1.126.2](https://github.com/LostRuins/koboldcpp/releases/tag/v1.126.2) | `2307290b5dd7d8a2c37975344627a10af892393c8dcf9a565ebe49b3e4406847` |
| `modelos\gemma-4-26B-A4B-it-UD-Q4_K_M.gguf` | [unsloth/gemma-4-26B-A4B-it-GGUF](https://huggingface.co/unsloth/gemma-4-26B-A4B-it-GGUF) | `f2c28b3dc4776931ac6f879e11f203dec637ea0f14267a86ec8f6165f63f293f` |
| `modelos\gpt-oss-20b-MXFP4.gguf` | [ggml-org/gpt-oss-20b-GGUF](https://huggingface.co/ggml-org/gpt-oss-20b-GGUF) | `27cd6c432c7672cb812a92f611cf3ba7bbc35928262bb1e1253ff4ee6ae35901` |
| `modelos\Qwen3.5-9B-Q4_K_M.gguf` | [unsloth/Qwen3.5-9B-GGUF](https://huggingface.co/unsloth/Qwen3.5-9B-GGUF) | `03b74727a860a56338e042c4420bb3f04b2fec5734175f4cb9fa853daf52b7e8` |
| `modelos\Nemotron-3.5-Bolt-E4B-Q4_K_M.gguf` | [nvidia/NVIDIA-Nemotron-3.5-Bolt-E4B-4GB](https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Bolt-E4B-4GB) | `813360d24b7a366bd376f6ad479d4064d33c00568a9ca69eee514832f31f6514` |
| `modelos\Qwen3.5-4B-Q4_K_M.gguf` | [unsloth/Qwen3.5-4B-GGUF](https://huggingface.co/unsloth/Qwen3.5-4B-GGUF) | `00fe7986ff5f6b463e62455821146049db6f9313603938a70800d1fb69ef11a4` |

Para verificar a mano: `certutil -hashfile modelos\NOMBRE.gguf SHA256` y compara.
Usa siempre repositorios oficiales o de quantizadores de confianza (unsloth, bartowski, ggml-org). Nunca enlaces sueltos de comentarios o mensajes.

### 4. Las configuraciones (`configs\*.kcpps`)
Ya vienen hechas. Se crearon sin interfaz gráfica con la opción `--exportconfig` de KoboldCpp, con la **ruta del modelo relativa** (`modelos\archivo.gguf`, sin letra de unidad), así funcionan sea cual sea la letra que Windows asigne al pendrive:

```bat
koboldcpp.exe --model modelos\gemma-4-26B-A4B-it-UD-Q4_K_M.gguf --usecuda --gpulayers -1 --contextsize 16384 --exportconfig configs\gemma.kcpps
koboldcpp.exe --model modelos\gpt-oss-20b-MXFP4.gguf --usecuda --gpulayers -1 --contextsize 16384 --exportconfig configs\gptoss.kcpps
koboldcpp.exe --model modelos\Qwen3.5-9B-Q4_K_M.gguf --usecuda --gpulayers -1 --contextsize 8192 --exportconfig configs\qwen9b.kcpps
koboldcpp.exe --model modelos\Nemotron-3.5-Bolt-E4B-Q4_K_M.gguf --usecuda --gpulayers -1 --contextsize 8192 --exportconfig configs\nemotron.kcpps
koboldcpp.exe --model modelos\Qwen3.5-4B-Q4_K_M.gguf --usecpu --gpulayers 0 --contextsize 4096 --exportconfig configs\qwen4b-cpu.kcpps
```
(`--gpulayers -1` = capas en GPU automáticas.) Ejecútalos con la raíz del pendrive como carpeta actual (`cd /d E:\`). Los nombres de los `.kcpps` deben ser exactamente esos: son los que espera `MENU.bat`.

### 5. Probar
`MENU.bat` > opción 1. Cuando salga que el servidor escucha, se abre http://localhost:5001. Escribe algo y comprueba que responde. Para comprobar que va sin internet, desconecta la red y arranca cualquier modelo.

Por defecto KoboldCpp solo escucha en tu propio PC (localhost); no queda expuesto a la red.

## Problemas frecuentes

- **"No encuentro configs\xxx.kcpps"**: falta ese archivo o el nombre no coincide.
- **No encuentra el modelo**: el `.gguf` no está en `modelos\` con el nombre exacto, o has guardado un `.kcpps` nuevo con la letra de unidad dentro. Ábrelo con el Bloc de notas, busca `.gguf` y quita la letra (`"E:\\modelos\\x.gguf"` pasa a `"modelos\\x.gguf"`).
- **Error de memoria (out of memory / CUDA error)**: el modelo no cabe. Baja el contexto (8192 o 4096), pon menos capas en GPU, o usa un modelo más pequeño.
- **Va muy lento (palabra a palabra)**: está usando mucha RAM o CPU. Usa un modelo más pequeño o comprueba que el preset es CUDA/Vulkan y no CPU.
- **Tarda mucho en arrancar**: normal, copia el modelo del pendrive a la memoria. Con un pendrive lento, Gemma puede tardar 10 minutos o más. Una vez cargado va a velocidad normal.
- **El antivirus bloquea koboldcpp.exe**: falso positivo habitual en programas empaquetados. Descárgalo solo del GitHub oficial y verifica el hash.
- **El navegador no se abre**: escribe `http://localhost:5001`.

## Limitaciones

- No saben nada posterior a su entrenamiento y no buscan en internet.
- Son modelos pequeños: útiles para redactar, resumir, traducir, explicar y ayudar con código sencillo, pero se equivocan e inventan más que una IA online grande. Verifica lo importante.
- El rendimiento depende al 100 % del PC donde lo enchufes.

## Licencias

- Los scripts y configuraciones de este repositorio: [MIT](LICENSE).
- [KoboldCpp](https://github.com/LostRuins/koboldcpp) y cada modelo tienen su propia licencia, que debes consultar en su página oficial antes de usarlos o redistribuirlos. Este repositorio no incluye ninguno de ellos.
