# opendiff.nvim

Review uncommitted changes against HEAD in Neovim.

## Usage

`<leader>gd` or `:OpenDiff` opens a tab with the changed files on the left. The selected file opens in full, with added lines highlighted and removed lines shown inline above them.

| Key | Action |
|---|---|
| `<CR>` | Open the file under the cursor |
| `R` | Reload changes |
| `q` | Close the review tab |

## Install

With lazy.nvim:

```lua
{ "julio-Cortes/opendiff.nvim" }
```
