# My website on dock.foxi.lu (sample project)

A tiny website that runs in a container on **dock.foxi.lu**. Copy it, change
it, and put it online. Every step has commands you can copy and paste.

## Placeholders: replace these with your own values

When you see one of these words in a command, replace it (including the
capital letters) with your own value. The dock.foxi.lu dashboard shows yours.

| Placeholder | What to put there | Example |
| --- | --- | --- |
| `YOUR-USER` | your login name for dock.foxi.lu | `doejo123` |
| `YOUR-PORT` | your port from the dashboard | `20042` |
| `YOUR-SITE` | your web address name | `jonas` → `https://jonas.dock.foxi.lu` |
| `YOUR-GITHUB-NAME` | your GitHub user name | `jonasdoe` |
| `YOUR-REPO` | the name of your copy of this repository | `my-website` |

## What is in this project

| File | What it is |
| --- | --- |
| `site/index.html` | **Your web page.** Edit this. |
| `site/style.css` | Colours and layout. Edit this too. |
| `Containerfile` | The recipe that packs your site and a web server (nginx) into an image. |
| `compose.yaml` | Optional: the `podman run` command written in a file. |
| `.gitignore` | Files git must never upload (like passwords). |
| `.dockerignore` | Files that don't go into the image. |
| `.github/workflows/` | GitHub checks on every push that your site still builds. |

---

## Put it online, step by step

### Step 1: Make your own copy on GitHub

On this repository's GitHub page, click the green **Use this template**
button, then **Create a new repository**. Give it a name (`YOUR-REPO`),
choose **Public**, and click **Create repository**.

### Step 2: Log in to the server

```bash
ssh YOUR-USER@dock.foxi.lu
```

Type your password when asked. You see nothing while typing; that is normal.

### Step 3: Download your project

```bash
git clone https://github.com/YOUR-GITHUB-NAME/YOUR-REPO.git ~/mysite
cd ~/mysite
```

### Step 4: Build the image

```bash
podman build -t mysite .
```

Don't forget the `.` at the end: it means "the Containerfile in this folder".

### Step 5: Start it

```bash
podman run -d --name mysite --restart=always -p YOUR-PORT:80 localhost/mysite
```

- `-d` runs it in the background.
- `--name mysite` names the container.
- `--restart=always` starts it again if it stops.
- `-p YOUR-PORT:80` connects **your port** on the server to port 80 inside
  the container. Your port always comes first.

### Step 6: Look at it

Open **https://YOUR-SITE.dock.foxi.lu** in your browser. 🎉

`podman ps` shows if your container is running.

---

## Keep it running after you log out

Run these **once**:

```bash
loginctl enable-linger
systemctl --user enable --now podman-restart.service
```

The first keeps your containers running after you log out. The second starts
them again after the server restarts.

---

## Change your website

Edit `site/index.html` or `site/style.css` on your computer or on GitHub
(click the ✏️ pencil, then **Commit changes**). Then on the server:

```bash
cd ~/mysite
git pull
podman build -t mysite .
podman rm -f mysite
podman run -d --name mysite --restart=always -p YOUR-PORT:80 localhost/mysite
```

Download the changes, build a new image, remove the old container, start the
new one.

> Don't edit files directly on the server, or `git pull` will complain.

---

## Never put passwords on GitHub

Your repository is public: anyone can read it. Never write passwords or keys
into your files. If you need them later, put them in a file called `.env` on
the server. `.gitignore` makes sure git never uploads it.

---

## Common errors

| You see | What to do |
| --- | --- |
| `the container name "mysite" is already in use` | `podman rm -f mysite`, then run again. |
| `address already in use` | An old container uses your port: `podman ps -a`, then `podman rm -f NAME`. |
| Website shows **Bad Gateway** or **404 page not found** | Container not running or wrong port. Check `podman ps` and `podman logs mysite`. |
| Website stops after you log out | Run the two commands in [Keep it running](#keep-it-running-after-you-log-out). |
| `Your local changes ... would be overwritten` on `git pull` | `git stash`, then `git pull` again. |
| `Permission denied (publickey)` on `git clone` | Use the `https://github.com/...` address. |
| `Username for 'https://github.com':` on `git clone` | Wrong name, or the repository is private. Make it public. |
| My change doesn't show | You forgot to build and run again, or reload with `Ctrl+Shift+R`. |
| `no space left on device` | `podman image prune -a` |

## Cheat sheet

| I want to… | Command |
| --- | --- |
| See what is running | `podman ps` |
| See all containers | `podman ps -a` |
| Read error messages | `podman logs --tail 50 mysite` |
| Restart | `podman restart mysite` |
| Remove the container | `podman rm -f mysite` |

## Optional: podman-compose

Replace `YOUR-PORT` in `compose.yaml`, then use `podman-compose up -d --build`
instead of Steps 4 and 5 (and for updates, after `git pull`).

## Help

- The **Help** page on the dock.foxi.lu dashboard explains the basics.
- Stuck? Copy the **exact** error message and the command you ran, and ask
  your teacher.
