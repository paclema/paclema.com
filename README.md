### paclema.com
This repository contains the source code for my personal website [paclema.com](https://paclema.com).
It is built using [Hugo](https://gohugo.io/) with the [Hextra](https://imfing.github.io/hextra/) theme as a Hugo module.

## Development server

The development server (`hugo server`) renders the site live from the source code: every saved change is visible right away, drafts included.

### With Hugo installed

It needs Hugo extended, Go and Git installed (Go and Git are required to download the Hextra theme as a Hugo module). To install Hugo, follow the instructions on the [Hugo installation page](https://gohugo.io/getting-started/installing/).

Run hugo server with:
```bash
hugo server --buildDrafts --bind "0.0.0.0" --disableFastRender
```

### With Docker compose (recommended)

This is the default and easiest way to run the development server, since it only needs Docker. The [docker-compose.yml](docker-compose.yml) runs `hugo server -D` in a container over this repo folder, on port `1313`:
```bash
docker compose up -d
```

In case that you want to make a cleanup of Hugo´s cache, you can run the following command:
```bash
docker compose --profile cleanup run --rm cleanup
```
This will remove the Hugo cache and temporary files, and if the server is running, it will restart it automatically. But if the server is not running, it will skip the restart and just clean the cache and temporary website files.

And to clean and restart the stack, you can run:
```bash
docker compose down
docker compose --profile cleanup run --rm cleanup
docker compose up -d
```

To access the container log, you can run:
```bash
docker compose logs -f server
```

## Production Docker image

On every push to the `production` branch, the GitHub Actions workflow [production-image.yml](.github/workflows/production-image.yml) builds the [Dockerfile](Dockerfile) and publishes the image to GitHub Container Registry:

* `ghcr.io/paclema/paclema.com:production`: always the latest production build.
* `ghcr.io/paclema/paclema.com:sha-<commit>`: one tag per build, to roll back to a previous version.

The Dockerfile has two stages:
1. Hugo renders the site into static files (`hugo --minify --gc`, without drafts). The `.git` folder is copied too, because `enableGitInfo` reads the git history to get the "last updated" date of every page. For that reason the workflow checks out the full history (`fetch-depth: 0`).
2. nginx serves those files with [docker/nginx.conf](docker/nginx.conf). The final image only has the generated website, not the source code.

The workflow can also be started by hand from the *Actions* tab of the repo (*Production image → Run workflow*).

### Run the image

```bash
docker run -d --name paclema.com --restart unless-stopped -p 8080:80 ghcr.io/paclema/paclema.com:production
```

Or with docker compose:
```yaml
services:
  server:
    image: ghcr.io/paclema/paclema.com:production
    container_name: paclema.com
    restart: unless-stopped
    ports:
      - "8080:80"
```

The image only serves plain HTTP: HTTPS is expected to be handled by a reverse proxy in front of it.

### Build and test the image locally

```bash
docker build -t paclema.com:local .
docker run --rm -p 8080:80 paclema.com:local
```
And open `http://localhost:8080`.

## Publish a new version

1. Work on `development` and push it.
2. When it is ready, merge `development` into `master`:
   ```bash
   git checkout master
   git pull
   git merge development
   git push origin master
   ```
3. Publish `master` to `production`. Both branches always point to the same commit:
   ```bash
   git push origin master:production
   ```
   If git rejects the push, `production` has commits that are not in `master`: check them before doing anything else, do not force the push.
4. Wait for the *Production image* workflow to finish (*Actions* tab) and update the running container to the new image, from the folder of its docker compose:
   ```bash
   docker compose pull
   docker compose up -d
   ```
5. Go back to `development`:
   ```bash
   git checkout development
   ```

## Other useful information:

### To create new hugo site:

```bash
hugo new site mysite
cd mysite
```

And create a new page:
```bash
hugo new posts/my-new-post.md
```


### Replace default theme:

```bash
git submodule deinit -f themes/old-theme
git rm -f themes/old-theme
rm -rf .git/modules/themes/old-theme
```

Then add the new theme:
```bash
git submodule add https://github.com/imfing/hextra themes/hextra
```

lastly, the config.toml file should be updated to use the new theme:
```toml
theme = "hextra"
```

### Installation Hextra theme via hugo module:

Official instructions for installing the Hextra theme using Hugo modules can be found [here](https://imfing.github.io/hextra/docs/getting-started/#steps).

```bash
# Initialize Hugo site
hugo new site my-site --format=yaml

# Initialize hugo module
hugo mod init github.com/username/my-site

# Add Hextra theme
hugo mod get github.com/imfing/hextra
```

Configure the theme in `config.yaml`:
```yaml
module:
  imports:
    - path: github.com/imfing/hextra
```
After configuring the modules, update them all with:
```bash
hugo mod get -u
```

### Configure Text Fonts:
It needs to be created a custom CSS file in `assets/css/custom.css` to import the fonts and configure them with:

```css
.content {
  font-family: "Times New Roman", Times, serif;
}
```

More info in the [Hextra Advanced Customization Documentation](https://imfing.github.io/hextra/docs/advanced/customization/).
