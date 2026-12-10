# My website on dock.foxi.lu (sample project)

This is a **sample project**: a tiny website that runs in a container on
**dock.foxi.lu**. Copy it, change it, and put it online. Every step below has
commands you can copy and paste.

There are two versions in this repository:

| Version | Folder | Use it when |
| --- | --- | --- |
| **Static website** (HTML + CSS) | the main folder | You just want a web page. **Start here.** |
| **Flask app** (Python) | [`flask-app/`](flask-app/) | You want Python code to make your pages. |

---

## Words you will see

- **Container**: a small, closed box that holds your website and the program
  that serves it. It runs on the server.
- **Image**: the recipe result. You *build* an image once, then *run* it as a
  container.
- **Containerfile**: the recipe for the image (same thing as a "Dockerfile").
- **Port**: a number that says where your container can be found on the
  server. You get **your own port** from the dock.foxi.lu dashboard.
- **podman**: the program that builds and runs containers on dock.foxi.lu.

## Placeholders: replace these with your own values

Whenever you see one of these words in a command, replace it (including the
capital letters) with your own value:

| Placeholder | What to put there | Example |
| --- | --- | --- |
| `YOUR-USER` | your login name for dock.foxi.lu | `doejo123` |
| `YOUR-PORT` | your port from the dashboard | `20042` |
| `YOUR-SITE` | your web address name from the dashboard | `jonas` → `https://jonas.dock.foxi.lu` |
| `YOUR-GITHUB-NAME` | your GitHub user name | `jonasdoe` |
| `YOUR-REPO` | the name of your copy of this repository | `my-website` |

> The dashboard shows your exact login line, port and address. Keep it open
> in another tab.

---

## What is in this project

```
.
├── site/                 ← YOUR WEBSITE: edit these files
│   ├── index.html
│   └── style.css
├── nginx/default.conf    web server settings (you can leave this alone)
├── Containerfile         the recipe to build the image
├── compose.yaml          optional: the same setup written in a file
├── .env.example          example settings; copy it to .env
├── .gitignore            files git must never upload (like .env)
├── .dockerignore         files that must not go into the image
├── deploy/               optional, advanced: run as a systemd service
├── flask-app/            the Python (Flask) version
└── .github/workflows/    GitHub checks that the image still builds
```

---

## Put it online, step by step

### Step 1: Make your own copy on GitHub

1. On this repository's GitHub page, click the green **Use this template**
   button, then **Create a new repository**.
2. Give it a name (this is `YOUR-REPO`) and choose **Public**.
3. Click **Create repository**.

> Keep the repository **public**. The server can then download it without a
> password. (Never put passwords in your repository anyway, see
> [Secrets](#secrets-passwords-and-the-env-file).)

### Step 2: Log in to the server

Open a terminal (on Windows: *PowerShell* or *Terminal*) and type:

```bash
ssh YOUR-USER@dock.foxi.lu
```

Type your password when asked. You see nothing while typing it; that is normal.

### Step 3: Download your project to the server

```bash
git clone https://github.com/YOUR-GITHUB-NAME/YOUR-REPO.git ~/mysite
cd ~/mysite
```

Now your files are in the folder `mysite` in your home folder.

### Step 4: Build the image

```bash
podman build --format docker -t mysite .
```

- `-t mysite` gives the image the name `mysite`.
- The `.` at the end means "use the Containerfile in this folder". Don't forget it!
- `--format docker` keeps the health check working.

The first build downloads the base image and takes a minute. It ends with
`Successfully tagged localhost/mysite:latest`.

### Step 5: Start the container

```bash
podman run -d --name mysite --restart=always -p 127.0.0.1:YOUR-PORT:8080 localhost/mysite
```

What this means:

- `-d` runs it in the background.
- `--name mysite` names the container, so you can stop or restart it later.
- `--restart=always` starts it again if it crashes.
- `-p 127.0.0.1:YOUR-PORT:8080` connects **your port** on the server to
  **port 8080 inside** the container. Your port always comes first.
  `127.0.0.1` means: only reachable through your https address, not directly.

> **Port 8080, not 80.** This sample listens on port **8080** inside the
> container, because it runs as a normal user and not as root. If you copy a
> command that ends in `:80`, change it to `:8080` for this project.

### Step 6: Check that it works

```bash
podman ps
curl http://127.0.0.1:YOUR-PORT/health
```

`podman ps` should show `mysite` with `Up ... (healthy)` (it says `starting`
for the first 30 seconds). `curl` should print `ok`.

Now open **https://YOUR-SITE.dock.foxi.lu** in your browser. 🎉

---

## Keep it running after you log out

By default your containers stop when you log out. Run these **once**:

```bash
loginctl enable-linger
systemctl --user enable --now podman-restart.service
```

- `enable-linger` lets your containers keep running after you log out.
- `podman-restart.service` starts every container that has
  `--restart=always` again after the server reboots.

Check it: log out (`exit`), wait a minute, and open your website. It should
still work.

> If `loginctl enable-linger` says *access denied*, ask your teacher to turn
> it on for your account.

> **Advanced:** the file [`deploy/mysite.container`](deploy/mysite.container)
> shows how to run your site as a real systemd service with *Quadlet*.
> You don't need it if the two commands above work.

---

## Change your website and update it

The best way: **edit on your computer or on GitHub, then pull on the server.**

1. Change `site/index.html` or `site/style.css` (on GitHub: open the file,
   click the ✏️ pencil, then **Commit changes**).
2. Log in to the server and run:

```bash
cd ~/mysite
git pull
podman build --format docker -t mysite .
podman rm -f mysite
podman run -d --name mysite --restart=always -p 127.0.0.1:YOUR-PORT:8080 localhost/mysite
```

That's: download the changes, build a new image, remove the old container,
start a new one. Your website is down for about one second.

> Don't edit files directly on the server. Then `git pull` can't overwrite
> them and you get an error (see [Common errors](#common-errors)).

---

## The Flask (Python) version

Everything works the same, but in the `flask-app` folder and with a settings
file. If your repository is already cloned as in Step 3:

```bash
cd ~/mysite/flask-app
cp .env.example .env
nano .env
```

In `nano`, set `PORT=` to your port and paste a secret key after
`SECRET_KEY=`. Make a secret key with:

```bash
python3 -c "import secrets; print(secrets.token_hex(32))"
```

Save in nano with `Ctrl+O`, `Enter`, then quit with `Ctrl+X`. Then build and run:

```bash
podman build --format docker -t myflask .
podman run -d --name myflask --restart=always --env-file .env -p 127.0.0.1:YOUR-PORT:8080 localhost/myflask
```

`--env-file .env` gives your settings to the app. Only one container can use
your port, so remove the static one first (`podman rm -f mysite`) if it runs.

To update: `git pull`, then the build and run lines again, with
`podman rm -f myflask` before `podman run`.

Read [`flask-app/README.md`](flask-app/README.md) for more.

---

## Optional: use podman-compose instead

`compose.yaml` writes the whole `podman run` command into a file. Instead of
Steps 4 and 5:

```bash
cd ~/mysite
cp .env.example .env
nano .env          # set PORT=YOUR-PORT
podman-compose up -d --build
```

To update: `git pull` and then `podman-compose up -d --build` again.
To stop: `podman-compose down`.

Use either `podman run` **or** `podman-compose` for one site, not both.

---

## Secrets, passwords and the .env file

- **Never** write passwords, API keys or secret keys into your code or into
  `compose.yaml`. Your repository is public: anyone can read it, and bots
  search GitHub for passwords all day.
- Put them into a file called **`.env`** on the server. The `.gitignore`
  file makes sure git never uploads `.env`.
- `.env.example` shows *which* settings exist, with fake values. That one is
  safe to upload.
- If you uploaded a password by mistake: **change the password**. Deleting
  the file is not enough, because GitHub keeps the history.

---

## Common errors

| You see | What it means | What to do |
| --- | --- | --- |
| `Error: ... the container name "mysite" is already in use` | An old container with that name exists. | `podman rm -f mysite`, then run again. |
| `address already in use` | Something already uses your port, probably an old container. | `podman ps -a` to find it, then `podman rm -f NAME`. |
| `bind: permission denied` on a port | You used a port that isn't yours, or one below 1024. | Use **your** port from the dashboard. |
| Website shows **Bad Gateway** or **404 page not found** (from Traefik) | Your container isn't running, or the port is wrong. | `podman ps`. Check that you wrote `YOUR-PORT:8080`, not `:80`. Read `podman logs mysite`. |
| Website worked, then stopped after you logged out | Linger is not on. | See [Keep it running](#keep-it-running-after-you-log-out). |
| `podman ps` shows `unhealthy` | The app inside doesn't answer. | `podman logs --tail 50 mysite`. |
| `HEALTHCHECK is not supported for OCI image format` | You built without `--format docker`. | Only a warning. Build again with `--format docker` to get health checks. |
| `Error: no container with name or ID "mysite" found` | It isn't created yet, or has another name. | `podman ps -a` shows all names. |
| `error: Your local changes ... would be overwritten by merge` | You changed files on the server. | `git stash`, then `git pull` (your server changes are put aside). |
| `Permission denied (publickey)` on `git clone` | You used the `git@github.com:` address. | Use the `https://github.com/...` address. |
| `Username for 'https://github.com':` on `git clone` | The repository is private or the name is wrong. | Check the name. Make the repository public. |
| `no such file or directory: Containerfile` | You are in the wrong folder. | `cd ~/mysite`, then build again. |
| My change doesn't show | You didn't rebuild, or your browser shows an old copy. | Build + `rm -f` + run again. Reload with `Ctrl+Shift+R`. |
| `no space left on device` | Old images fill your disk. | `podman image prune -a` (deletes images no container uses). |

---

## Cheat sheet

| I want to… | Command |
| --- | --- |
| See what is running | `podman ps` |
| See all containers, also stopped | `podman ps -a` |
| Read my app's messages and errors | `podman logs --tail 50 mysite` |
| Restart | `podman restart mysite` |
| Stop / start | `podman stop mysite` / `podman start mysite` |
| Remove the container | `podman rm -f mysite` |
| Open a shell inside | `podman exec -it mysite sh` |
| See memory and CPU use | `podman stats --no-stream` |
| Clean up old images | `podman image prune -a` |

---

## Why is it built this way? (best practices)

You can copy these ideas into your own projects:

1. **Pinned base image** (`nginx-unprivileged:1.30-alpine`,
   `python:3.14-slim-trixie`). The exact version is written down, so your
   build gives the same result next month. To update, change the number on
   purpose and test.
2. **Small base images** (`alpine`, `slim`). Less to download, less that can
   have security holes.
3. **Full image names** (`docker.io/...`). Podman never has to guess where an
   image comes from.
4. **Not running as root.** The app runs as a normal user inside the
   container. If someone breaks into your app, they can do much less.
5. **Health check.** Podman checks `/health` every 30 seconds, so you can see
   at once if your app is stuck.
6. **`.dockerignore`.** Keeps `.git`, `.env` and other junk out of the image.
7. **`.gitignore` + `.env`.** Secrets stay on the server and never go to
   GitHub.
8. **Pinned Python packages** (`flask==3.1.3`). Same reason as point 1.
9. **Port bound to `127.0.0.1`.** Only the dock.foxi.lu proxy can reach your
   container; visitors always go through https.
10. **Automatic check on GitHub.** The workflow in `.github/workflows/`
    builds both images on every push. A red ❌ in the **Actions** tab means
    the build is broken, before you even log in to the server.

---

## Help

- The dock.foxi.lu dashboard shows your port, address and ready-made commands.
- Wiki: https://wiki.dock.foxi.lu/
- Stuck? Copy the **exact** error message and the command you ran, and ask
  your teacher.
