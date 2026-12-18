# Releasing a new image version

Releases are built and pushed by GitHub Actions
([`publish.yml`](../.github/workflows/publish.yml)) when a `v*` tag is pushed.
amd64 and arm64 are built natively on separate runners (no QEMU), then merged
into one multi-arch tag on Docker Hub. Locally, only `task build` (own arch)
is needed for testing.

## Steps

1. **Bump the image tag** in [`build/.env`](../build/.env):

   ```dotenv
   IMAGE_TAG=debian-0.0.4
   ```

   The workflow tags the image from `IMAGE_TAG`, **not** from the git tag.
   Forgetting this overwrites the previous image on Docker Hub.

   Then regenerate the devcontainer's `.env` so the tags match:

   ```sh
   task devcontainer:sync-env
   ```

2. **Test locally** (own arch only):

   ```sh
   task build
   ```

3. **Commit and push** everything that should be in the release:

   ```sh
   git add -A
   git commit -m "chore(release): bump image tag to debian-0.0.4"
   git push
   ```

   Wait for CI to go green (`gh run watch`): the publish workflow does not
   wait for CI.

4. **Tag the commit that contains the changes** and push the tag:

   ```sh
   git tag -a v0.0.4 -m "v0.0.4"
   git push origin v0.0.4
   ```

   - `-a` creates an *annotated* tag (tagger, date, message): use it for
     releases. Without `-a` you get a *lightweight* tag (just a name
     pointing at a commit), which `git push --follow-tags` ignores.
   - `-m` is the tag message; without it git opens your editor.
   - If the commit isn't pushed yet, `git push --follow-tags` pushes the
     commit and the tag in one go.

5. **Verify**:

   ```sh
   gh run watch
   task validate:image-build
   ```

   The inspect output must list both `linux/amd64` and `linux/arm64`.

## Gotchas

- **`git tag <word>` creates a tag.** `git tag list` makes a tag named
  `list`; to list tags just run `git tag`.
- **Deleting a tag** is local and remote separately:

  ```sh
  git tag -d v0.0.4                 # local
  git push origin --delete v0.0.4   # GitHub
  ```

  This does not remove the image from Docker Hub. Prefer releasing the next
  version over moving an existing tag.
- **Don't use `sudo` in the Dockerfile.** Under QEMU emulation (local arm64
  builds) setuid is ignored and `sudo` fails with
  `effective uid is not 0`. Do root work before `USER $USERNAME`.
