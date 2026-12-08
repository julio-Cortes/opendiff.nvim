# opendiff.nvim

Review uncommitted changes against HEAD in Neovim.

## Usage

`:OpenDiff` opens a tab with the changed files on the left. The selected file opens in full, with added lines highlighted and removed lines shown inline above them.

| Key | Action |
|---|---|
| `<CR>` | Open the file under the cursor |
| `R` | Reload changes |
| `q` | Close the review tab |

## Install

With lazy.nvim:

```lua
{ dir = "~/jick/open-source/opendiff.nvim", cmd = "OpenDiff" }
```
