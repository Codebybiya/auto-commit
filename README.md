# Auto commit

A GitHub Actions workflow that commits to this repository by itself, several times a day, with no computer left running.

## What it does

Every 2 hours the workflow runs `scripts/auto_commit.sh`, which appends a line to `activity.log`, commits it, and pushes. The number of commits per day varies:

| Share of days | Commits that day |
| ------------- | ---------------- |
| about 60%     | 3 or 4           |
| about 30%     | 7 or 8           |
| about 10%     | 10               |

The commits are spread across the day rather than made all at once.

## Setup

1. Create an empty repository on GitHub (no README, no licence).
2. Push this folder to it:

   ```bash
   git add .
   git commit -m "Set up auto commit"
   git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
   git push -u origin main
   ```

3. On GitHub, open the **Actions** tab, pick **Auto commit**, and press **Run workflow** to test it. A new `activity:` commit should appear within a minute.

After that it runs on its own.

## Settings

Optional repository variables, under **Settings → Secrets and variables → Actions → Variables**:

| Variable       | Purpose                                         | Default                      |
| -------------- | ----------------------------------------------- | ---------------------------- |
| `TIMEZONE`     | Decides when a "day" starts, e.g. `Asia/Karachi` | `UTC`                        |
| `COMMIT_NAME`  | Name on the commits                             | repository owner             |
| `COMMIT_EMAIL` | Email on the commits                            | owner's GitHub noreply email |

To change how many commits are made, edit the target block near the top of `scripts/auto_commit.sh`.

## When commits show on your contribution graph

- The repository must not be a fork, and the commits must be on its default branch.
- The commit email must belong to your GitHub account. The default noreply address does.
- For a private repository, turn on **Private contributions** in your profile's contribution settings.

## Stopping it

Actions tab → **Auto commit** → **⋯** → **Disable workflow**.
