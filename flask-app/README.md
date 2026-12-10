# Flask version

A tiny Python web app. Read the main [README](../README.md) first: the steps
are the same, only the folder and the settings file are different.

## Files

| File | What it does |
| --- | --- |
| `app.py` | Your Python code. Each `@app.route(...)` is one page. |
| `templates/index.html` | The HTML for your pages (Jinja template). |
| `static/style.css` | Your colours and layout. |
| `requirements.txt` | Python packages, with pinned versions. |
| `Containerfile` | The recipe to build the image. |
| `.env.example` | Example settings. Copy to `.env` and fill in. |
| `compose.yaml` | Optional, for `podman-compose up -d --build`. |

## Run it on dock.foxi.lu

```bash
cd ~/mysite/flask-app
cp .env.example .env
nano .env                       # set PORT and SECRET_KEY
podman build --format docker -t myflask .
podman rm -f myflask            # only needed if it ran before
podman run -d --name myflask --restart=always --env-file .env -p 127.0.0.1:YOUR-PORT:8080 localhost/myflask
curl http://127.0.0.1:YOUR-PORT/health
```

## Add a page

Add this to `app.py` (above the `/health` route):

```python
@app.route("/about")
def about():
    return render_template("index.html", title="About me", now=None)
```

Push it to GitHub, then on the server: `git pull`, build, `rm -f`, run.

## Try it on your own computer (optional)

```bash
python3 -m venv .venv
source .venv/bin/activate       # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python app.py
```

Open http://127.0.0.1:8080. This uses Flask's test server with debug mode,
which is fine on your computer but **never** on the real server. The
container uses `gunicorn` instead.

## Good to know

- Your app runs behind the dock.foxi.lu proxy, which does the HTTPS.
  `ProxyFix` in `app.py` tells Flask about that.
- Settings like `SECRET_KEY` come from `.env` through `--env-file`. Read them
  in Python with `os.environ.get("NAME")`.
- Need to save data? Files inside a container are lost when you remove it.
  Ask your teacher about volumes before you store anything important.
