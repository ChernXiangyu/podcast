# Podcast Downloader and Transcriber

A Python project for downloading podcast episodes and transcribing them using OpenAI Whisper. This repository helps you archive and convert podcast audio files into text transcripts.

## Prerequisites

Before you begin, make sure you have the following installed:

1. **FFmpeg** - Required for audio processing
   - **macOS**: `brew install ffmpeg`
   - **Linux**: `sudo apt-get install ffmpeg` (Ubuntu/Debian) or `sudo yum install ffmpeg` (CentOS/RHEL)
   - **Windows**: Download from [ffmpeg.org](https://ffmpeg.org/download.html)

2. **podcast-archiver** - For downloading podcasts
   ```bash
   uv tool install podcast-archiver
   ```
   Or run directly without installing: `uvx podcast-archiver ...`

3. **uv** - Python package manager (used for environment management)
   - Install from [astral.sh/uv](https://astral.sh/uv)

## Installation

**Install dependencies using uv**:
   ```bash
   uv sync
   ```
   This will create a virtual environment and install all required packages.

> **Note**: This project has been tested on Apple Silicon Mac (M series). While it should work on other platforms, some adjustments may be needed.

## Usage

### Step 1: Download Podcast Episodes

We use [podcast-archiver](https://github.com/janw/podcast-archiver) to download podcasts. The tool automatically checks for existing episodes and only downloads missing ones, making it perfect for scheduled runs.

#### Quick Start

```bash
# Create the output directory first
mkdir -p ./data/audio

# Download the podcast
podcast-archiver --dir ./data/audio \
  --filename-template "{show.title}/{episode.published_time:%Y-%m-%d} - {episode.title}.{ext}" \
  --feed 1154105909
```

#### Command Breakdown

- **`podcast-archiver`**: The main program that scans RSS feeds and downloads episodes
- **`--dir ./data/audio`**: Specifies the root directory for downloaded files (must exist before running)
- **`--filename-template`**: Controls file naming and organization:
  - `{show.title}/` - Creates a subfolder named after the podcast
  - `{episode.published_time:%Y-%m-%d}` - Episode publish date in sortable format
  - `{episode.title}` - Episode title
  - `.{ext}` - Original file extension
- **`--feed 1154105909`**: The Apple Podcasts ID (automatically resolves to RSS feed URL)

**Example output path:**
```
./data/audio/Invest Like the Best/2025-12-20 - How to Analyze a Business.mp3
```

#### Using the Download Script

Alternatively, you can use the provided script:
```bash
bash downloader/download.sh
```

### Step 2: Transcribe Audio Files

Transcription is done using OpenAI Whisper through a Jupyter notebook.

1. **Start Jupyter Notebook**:
   ```bash
   jupyter notebook
   ```

2. **Open the transcription notebook**:
   - Navigate to `transcriber/audio2text.ipynb`

3. **Configure the audio path**:
   - Update the `audio_path` variable in the notebook to point to your downloaded podcast file
   - Example: `"../data/audio/Invest Like the Best with Patrick O'Shaughnessy/2025-11-25 - Episode Title.mp3"`

4. **Run the cells**:
   - The notebook will load the Whisper model and transcribe your audio file
   - Transcripts are saved to `data/text/` directory

#### Model Selection

The notebook uses the `small` model by default. You can change it to:
- `tiny` - Fastest, least accurate
- `base` - Fast, good for quick tests
- `small` - Balanced (default)
- `medium` - Better accuracy, slower
- `large` - Best accuracy, slowest

## Performance Notes

⚠️ **Important**: The transcription process can be **very slow** on CPU, especially for longer episodes. A 5-minute audio clip may take several minutes to transcribe on a standard CPU.

### GPU Acceleration

To significantly speed up transcription, you can use an **NVIDIA GPU** with CUDA support:

1. **Install CUDA-enabled PyTorch**:
   ```bash
   pip install torch torchvision --index-url https://download.pytorch.org/whl/cu118
   ```

2. **Verify GPU availability**:
   The notebook automatically detects and uses CUDA if available. You'll see `Using device: cuda` instead of `Using device: cpu` when running the first cell.

3. **Expected speedup**: GPU acceleration can provide **10-50x faster** transcription compared to CPU, depending on your GPU model.

> **Note**: GPU acceleration requires an NVIDIA GPU with CUDA support. Apple Silicon Macs (M series) use Metal acceleration, which is automatically handled by PyTorch but may not be as fast as NVIDIA GPUs.

## Project Structure

```
podcast/
├── data/
│   ├── audio/          # Downloaded podcast audio files
│   └── text/           # Generated transcriptions
├── downloader/
│   └── download.sh     # Download script
├── transcriber/
│   └── audio2text.ipynb # Transcription notebook
├── pyproject.toml      # Project dependencies
└── README.md           # This file
```

## Troubleshooting

- **FFmpeg not found**: Make sure FFmpeg is installed and available in your PATH
- **CUDA errors**: If you have an NVIDIA GPU but see CPU usage, check that PyTorch was installed with CUDA support
- **Out of memory**: Try using a smaller Whisper model (`tiny` or `base`) or process shorter audio segments

## Summary

This project provides a complete workflow for:
1. Downloading podcast episodes using `podcast-archiver`
2. Transcribing audio files using OpenAI Whisper
3. Organizing both audio and text files in a structured directory

The transcription process is CPU-intensive and can be slow, but GPU acceleration with NVIDIA CUDA can dramatically improve performance.
