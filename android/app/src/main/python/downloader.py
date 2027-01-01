import os
from pathlib import Path
from yt_dlp import YoutubeDL
from urllib.parse import urlparse
from yt_dlp.utils import DownloadError
import random
import string
from com.chaquo.python import Python # type: ignore

BASE_DIR = Path(__file__).resolve().parent

_ffmpeg_dir = None

def configure(ffmpeg_dir):
    global _ffmpeg_dir
    _ffmpeg_dir = ffmpeg_dir or None

def get_ffmpeg_location():
    if _ffmpeg_dir and os.path.isfile(os.path.join(_ffmpeg_dir, "ffmpeg")):
        return _ffmpeg_dir
    raise FileNotFoundError(
        "ffmpeg not found"
    )

def is_valid_url(url: str) -> bool:
    try:
        p = urlparse(url.strip())
        return p.scheme in ("http", "https") and bool(p.netloc)
    except ValueError:
        print("this url is invalid")
        return False

def is_supported_url(url: str) -> bool:
    opts = {"quiet": True, "skip_download": True, "noplaylist": True}
    try:
        with YoutubeDL(opts) as ydl:
            ydl.extract_info(url, download=False)
        return True
    except DownloadError:
        return False

class MediaContent:
    URL: str
    progress: float
    total: float
    downloaded: float
    filename: str
    folder: Path
    channel: str
    title: str
    duration_str: str
    viewers: int
    like_count: int
    thumbnail: str
    formats_list:dict = {
        "2160": False,
        "1440": False,
        "1080": False,
        "720": False,
        "480": False,
        "360": False,
        "240": False,
        "144": False
    }
    size_list:dict[str,float] = {
        "2160_size": 0,
        "1440_size": 0,
        "1080_size": 0,
        "720_size": 0,
        "480_size": 0,
        "360_size": 0,
        "240_size": 0,
        "144_size": 0
    }

    def progress_hook(self,d):
        if d['status'] == 'downloading':
            self.total = float(d.get('total_bytes') or 0)
            self.downloaded = float(d.get('downloaded_bytes'))
            if self.total > 0:
                self.progress = (self.downloaded / self.total)
            elif d.get("fragment_count"):
                frag_index = d.get('fragment_index') or 0
                frag_count = d.get('fragment_count')
                self.progress = (frag_index/frag_count) if frag_count > 0 else 0
            else:
                self.progress = -1
        elif d['status'] == 'finished':
            print('finished')

    def reset_info(self):
        self.URL = ""
        self.progress = 0
        self.total = 0
        self.downloaded = 0
        self.folder = Path(".")
        self.filename = None
        self.channel = "unknown"
        self.title = "unknown"
        self.duration_str = "00:00"
        self.viewers = 0
        self.like_count = 0
        self.thumbnail = None
        self.formats_list = {
            "2160": False,
            "1440": False,
            "1080": False,
            "720": False,
            "480": False,
            "360": False,
            "240": False,
            "144": False
        }
        self.size_list:dict[str,float] = {
            "2160_size": 0,
            "1440_size": 0,
            "1080_size": 0,
            "720_size": 0,
            "480_size": 0,
            "360_size": 0,
            "240_size": 0,
            "144_size": 0
        }

    def __init__(self):
        self.URL = ""
        self.progress = 0
        self.total = 0
        self.downloaded = 0
        self.folder = Path(".")
        self.filename = None
        self.channel = "unknown"
        self.title = "unknown"
        self.duration_str = "00:00"
        self.viewers = 0
        self.like_count = 0
        self.thumbnail = None
        self.formats_list = {
            "2160": False,
            "1440": False,
            "1080": False,
            "720": False,
            "480": False,
            "360": False,
            "240": False,
            "144": False
        }
        self.size_list:dict[str,float] = {
            "2160_size": 0,
            "1440_size": 0,
            "1080_size": 0,
            "720_size": 0,
            "480_size": 0,
            "360_size": 0,
            "240_size": 0,
            "144_size": 0
        }

    def get_content_info(self):
        ydl_opts = {
        }
        if is_supported_url(self.URL):
            with YoutubeDL(ydl_opts) as ydl:
                info = ydl.extract_info(self.URL, download=False)
                self.channel = info.get("channel")
                self.title = info.get("title")
                self.duration_str = info.get("duration_string")
                self.viewers = info.get("view_count")
                self.like_count = info.get("like_count")
                self.thumbnail = info.get("thumbnail")
                formats = info.get('formats', [])
                for f in formats:
                    format_size = f.get("filesize") or 0
                    format_note = f.get("format_note")
                    if format_note == "2160p" or format_note == "2160p60" or format_note == "2160p50":
                        self.formats_list["2160"] = True
                        self.size_list["2160_size"] = round(format_size / 1000000,1)
                    if format_note == "1440p" or format_note == "1440p60" or format_note == "1440p50":
                        self.formats_list["1440"] = True
                        self.size_list["1440_size"] = round(format_size / 1000000,1)
                    if format_note == "1080p" or format_note == "1080p60" or format_note == "1080p50":
                        self.formats_list["1080"] = True
                        self.size_list["1080_size"] = round(format_size / 1000000,1)
                    if format_note == "720p" or format_note == "720p60" or format_note == "720p50":
                        self.formats_list["720"] = True
                        self.size_list["720_size"] = round(format_size / 1000000,1)
                    if format_note == "480p":
                        self.formats_list["480"] = True
                        self.size_list["480_size"] = round(format_size / 1000000,1)
                    if format_note == "360p":
                        self.formats_list["360"] = True
                        self.size_list["360_size"] = round(format_size / 1000000,1)
                    if format_note == "240p":
                        self.formats_list["240"] = True
                        self.size_list["240_size"] = round(format_size / 1000000,1)
                    if format_note == "144p":
                        self.formats_list["144"] = True
                        self.size_list["144_size"] = round(format_size / 1000000,1)
        else:
            print("Valid URL, but no video could be found or the site isn't supported")
            raise ValueError("Valid URL, but no video could be found or the site isn't supported")
    
    def download_video(self,resolution):
        context = Python.getPlatform().getApplication()
        cache = context.getCacheDir().getAbsolutePath()
        random_string = ''.join(random.choices(string.ascii_letters + string.digits, k=8))
        ydl_opts = {
            'paths': {'home': str(self.folder), 'temp': cache},
            'format': f'bestvideo[height<={resolution}]+bestaudio/best',
            'merge_output_format': 'mp4',
            'ffmpeg_location': get_ffmpeg_location(),
            'outtmpl': str(self.folder / f'%(title)s_{random_string}.%(ext)s'),
            'progress_hooks' : [self.progress_hook],
            'windowsfilenames': True,
            'trim_file_name': 200,
            'updatetime': False,
        }
        if is_supported_url(self.URL):
            try:
                with YoutubeDL(ydl_opts) as ydl:
                    info =ydl.extract_info(self.URL, download=True)
                    self.filename = Path(ydl.prepare_filename(info)).with_suffix(".mp4")
            except Exception as e:
                print(f"Error occurred while downloading video: {e}")
                raise
        else:
            print("Valid URL, but no video could be found or the site isn't supported.")
            raise ValueError("URL not supported or no video found")

    def download_audio(self):
        random_string = ''.join(random.choices(string.ascii_letters + string.digits, k=8))
        ydl_opts = {
            'format': 'm4a/bestaudio/best',
            'ffmpeg_location': get_ffmpeg_location(),
            'outtmpl': str(self.folder / f'%(title)s_{random_string}.%(ext)s'),
            'progress_hooks' : [self.progress_hook],
            "windowsfilenames": True,
            'writethumbnail': True,
            'embedthumbnail': True,
            'addmetadata': True,
            'convertthumbnails': 'jpg',
            "trim_file_name": 200,
            'updatetime': False,
            'postprocessors': [{
                    'key': 'FFmpegExtractAudio',
                    'preferredcodec': 'mp3',
                    'preferredquality': '0',
                },
                {
                    'key': 'FFmpegMetadata',
                    'add_metadata': True,
                },
                {
                    'key': 'EmbedThumbnail',
                },
            ],
            
        }
        if is_supported_url(self.URL):
            try:
                with YoutubeDL(ydl_opts) as ydl:
                    info =ydl.extract_info(self.URL, download=True)
                    self.filename = Path(ydl.prepare_filename(info)).with_suffix(".mp3")
            except Exception as e:
                print(f"Error occurred while downloading audio: {e}")
                raise
        else:
            print("Valid URL, but no audio could be found or the site isn't supported.")
            raise ValueError("URL not supported or no audio found")

content = MediaContent()

download_status = {
    "downloaded" : False,
    "state" : "idle",
    "message" : "there is no download yet"
}

def get_content_info(url: str,folder):
    content.reset_info()
    context = Python.getPlatform().getApplication()
    cache = context.getCacheDir().getAbsolutePath()
    os.environ["TMPDIR"] = cache
    os.chdir(cache)
    download_status.update(downloaded=False, state="idle", message="there is no download yet")
    content.URL = url
    content.folder = Path(folder)
    content.get_content_info()
    return {
        "channel" : content.channel,
        "title" : content.title,
        "duration_string" : content.duration_str,
        "views" : content.viewers,
        "likes" : content.like_count,
        "thumbnail" : content.thumbnail,
        "formats" : content.formats_list,
        "sizes" : content.size_list,
    }

def download_video(resolution: int):
    if resolution < 144:
        download_status["downloaded"] = False
        download_status["state"] = "error"
        download_status["message"] = "Resolution must be at least 144p"
        raise ValueError("Resolution must be at least 144p")
    if not content.URL:
        download_status["downloaded"] = False
        download_status["state"] = "error"
        download_status["message"] = "Set a URL first."
        raise ValueError("Set a URL first.")
    try:
        download_status["downloaded"] = False
        download_status["state"] = "preparing"
        download_status["message"] = f"Preparing to download video at {resolution}p"
        content.download_video(resolution)
        download_status["downloaded"] = True
        download_status["state"] = "completed"
        download_status["message"] = f"Video downloaded at {resolution}p"
        return {
            "download": f"Video downloaded at {resolution}p as mp4",
            "file_path": str(content.filename)
        }
    except (ValueError, DownloadError) as e:
        download_status["downloaded"] = False
        download_status["state"] = "error"
        download_status["message"] = str(e)
        raise ValueError(f"Could not download: {e}")

def get_progress():
    return {
        "progress" : content.progress ,
        "total" : content.total,
        "downloaded" : content.downloaded,
        "status" : dict(download_status)
    }

def download_audio():
    if not content.URL:
        raise ValueError("Set a URL first.")
    try:
        download_status["downloaded"] = False
        download_status["state"] = "preparing"
        download_status["message"] = f"Preparing to download audio"
        content.download_audio()
        download_status["downloaded"] = True
        download_status["state"] = "completed"
        download_status["message"] = f"Audio downloaded as mp3"
        return {
            "download": "Audio downloaded as mp3",
            "file_path": str(content.filename)
        }
    except (ValueError, DownloadError) as e:
        download_status["downloaded"] = False
        download_status["state"] = "error"
        download_status["message"] = str(e)
        raise ValueError(f"Could not download: {e}")