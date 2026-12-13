# Media File Renamer

A lightweight, automated Batch script for Windows that first renames your photos and videos based on their original embedded EXIF date and time metadata. Then quickly convert iPhone photos and videos (`.heic` and `.mov`) into universally compatible formats (`.png` and `.mp4`). 

Organizing raw camera uploads or smartphone media exports into chronological order becomes effortless—images are given an `IMG_YYYY_MM_DD_HH_MM_SS` format and videos a `VID_YYYY_MM_DD_HH_MM_SS` format.

Conversion is powered by **FFmpeg**, the script handles downloading its own dependencies via high-speed CDN and runs entirely locally, protecting your privacy.

## 🌟 Features

- **Automated Metadata Parsing**: Uses [ExifTool](https://exiftool.org/) to read embedded timestamps from photos and videos.
- **Smart Timestamp Fallbacks**:
  - **Photos**: Prioritizes `DateTimeOriginal` $\\rightarrow$ `CreateDate` $\\rightarrow$ `FileModifyDate`.
  - **Videos**: Prioritizes `CreateDate` $\\rightarrow$ `CreationDate` $\\rightarrow$ `MediaCreateDate` $\\rightarrow$ `FileModifyDate`.
- **Duplicate Prevention**: Appends a numerical index (e.g., `-1`, `-2`) automatically if multiple files share the exact same timestamp.
- **Recursive Directory Scan**: Processes files in the target directory and subdirectories recursively.
- **Dependency Guard**: Automatically checks for the presence of required `ExifTool` executable files before running and displays helpful error messages if missing.
- **Zero-Click Dependency Setup:** Automatically downloads, extracts, and deploys the latest local `ffmpeg.exe` binary at blazing speed using GitHub CDN mirrors on its first run.
- **Smart Progress Counter:** Displays a clean, real-time counter (e.g., `[4/900] Processing IMG_6164.heic`) so you always know exactly how much work is left.
- **Smart Skipping (Resumable):** Instantly detects and skips previously converted files. If the process is interrupted, just run it again and it will pick up right where it left off.
- **Clean & Silent Terminal:** Suppresses all of FFmpeg's verbose technical banners and logs, showing you only essential processing information.
- **100% Private & Local:** No cloud uploads. Your media is processed strictly on your machine.

## 📁 Supported File Formats

| Category | File Extensions | Output Naming Format |
| :--- | :--- | :--- |
| **Photos** | `.jpg`, `.jpeg`, `.png`, `.heic`, `.dng`, `.cr2`, `.nef` | `IMG_YYYY_MM_DD_HH_MM_SS.ext` |
| **Videos** | `.mp4`, `.mov`, `.avi`, `.mkv`, `.m4v` | `VID_YYYY_MM_DD_HH_MM_SS.ext` |

## 📋 Prerequisites

- **Operating System**: Windows (Windows 10 / 11 recommended).
- **Powershell**: already installed.
- **ExifTool for Windows**: Downloadable from the official [ExifTool website](https://exiftool.org/).
- **Internet Connection:** Required **only during the very first run** to automatically fetch the local FFmpeg binary.

## 🛠️ How to Use

### Script
1. **Download** this repository &rarr; [DOWNLOAD HERE](https://github.com/0ern/Media_Renamer_and_Conversion/archive/refs/heads/main.zip)
2. **Extract** the downloaded `.zip` file.

### ExifTool
Because ExifTool is a standalone third-party executable, it must be placed alongside the script:

3. Go to the official website: [ExifTool](https://exiftool.org/)
4. Download the **Windows 64-bit zip package** (e.g., exiftool-XX.XX_64.zip).
5. Extract the contents of the ZIP file.
6. Rename `exiftool(-k).exe` to `exiftool.exe`.
7. Place both `exiftool.exe` and the `exiftool_files` folder inside the new-created folder `data` in the same directory as the script `_Media_Renamer_and_Conversion.bat`.

Your directory layout should look like this:
```
├── [Your photos and videos files & folders]
├── _Media_Renamer_and_Conversion.bat
└── data/
    ├── exiftool.exe
    └── exiftool_files/
```

## 🚀 How to Use
1. Place `_Media_Renamer_and_Conversion.bat` (and the `data` folder) into the folder containing the photos and videos you wish to rename.
2. Double-click `_Media_Renamer_and_Conversion.bat` to run it.
3. A Command Prompt window will open and display the progress:
  - It will first scan and rename all supported image files.
  - It will then scan and rename all supported video files.
  - It will convert iPhone multimedia files, if present, by replacing the original, so be aware.
4. Once the green `Operation completed!` notice appears, press any key to close the window.

Note: Photos or videos inside sub-folders will also be processed automatically.

## ⚙️ How It Works (Script Overview)
1. Environment Initialization: Sets UTF-8 encoding (`chcp 65001`) and sets the active directory to the batch script location.
2. Dependency Checking: Checks whether `exiftool.exe` and `exiftool_files/` exist. If missing, it outputs an error message in colored red PowerShell text with instructions.
3. Image Renaming: Executes ExifTool recursively (`-r`), parsing timestamps into `YYYY_MM_DD_HH_MM_SS` format and renaming files prefixed with `IMG_`.
4. Video Renaming: Executes ExifTool recursively (`-r`), applying video-specific EXIF metadata priorities and renaming files prefixed with `VID_`.

## 🤝 Credits

[This project](https://github.com/0ern/Media_Renamer_and_Conversion) relies on the following amazing open-source resources:
https://exiftool.org/
* [ExifTool](https://exiftool.org/) — Command-line application for reading, writing and editing meta information.
* [FFmpeg](https://ffmpeg.org/) — The ultimate multimedia framework.
* [yt-dlp FFmpeg Builds](https://github.com/yt-dlp/FFmpeg-Builds) — For providing high-speed, reliable CDN release mirrors for the FFmpeg Windows binaries.

---

## 📄 License
This project is open-source and free to use under the MIT License.
