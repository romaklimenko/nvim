# Neovim cheat sheet

Press `Space f c` to open this page in Neovim. Search it with `/` and return to your file with `Space b`.

Start in Normal mode. Press `Esc` to get there. Type `Space f f` one key at a time. Hold Ctrl for `Ctrl+W`, then release it before the next key. Press Enter after a command that starts with `:`, `/` or `?`.

| I want to | Keys |
| --- | --- |
| See the shortcut menu | Press `Space` and pause |
| Find a file or search the project | `Space f f` or `Space f g` |
| Switch between two files | `Space b` |
| Find any open buffer | `Space f b` |
| Go back after a jump, then forward | `Ctrl+O`, `Ctrl+I` |
| Save, close the window, quit all | `Space s`, `Space q`, `Space q a` |
| Undo, redo, repeat the last change | `u`, `Ctrl+R`, `.` |
| Change a word or rename a code symbol | `ciw` or `grn` |
| Copy a line to the system clipboard, then paste | `Space y y`, `Space p` |
| Open the file manager or Git status | `Space z z` or `Space g s` |

[Move](#move-around-a-file) · [Edit](#build-an-edit) · [Search](#search-and-replace) · [Clipboard](#copy-and-paste) · [Files](#find-files-and-switch-buffers) · [Splits](#arrange-windows-and-tabs) · [Quickfix](#work-through-search-results) · [Code](#navigate-code) · [Git](#review-and-commit-changes) · [Yazi](#browse-files-with-yazi) · [Terminal](#use-a-terminal) · [Russian layout](#work-in-the-russian-keyboard-layout) · [Setup](#install-and-check-the-setup)

## Move around a file

| Keys | Where you land |
| --- | --- |
| `h` `j` `k` `l` | Left, down, up, right. `h` and `l` stop at line boundaries |
| `5j`, `3k` | Five lines down, three lines up. Use the relative numbers in the margin |
| `gj`, `gk` | One screen line down or up within wrapped text |
| `w`, `b`, `e` | Next word, previous word, end of word |
| `W`, `B`, `E` | Same motions with whitespace as the separator. `foo.bar` counts as one word |
| `0`, `^`, `$` | First column, first nonblank character, last character |
| `f,`, `t,` | On the next comma, just before it. `F,` and `T,` search backward |
| `;`, `,` | Repeat the last character search in the same or opposite direction |
| `{`, `}`, `%` | Previous paragraph, next paragraph, matching bracket |
| `gg`, `42G`, `G` | First line, line 42, last line |
| `Ctrl+D`, `Ctrl+U` | Scroll half a screen down or up |
| `Ctrl+F`, `Ctrl+B` | Scroll a screen forward or back. In this tmux setup press `Ctrl+B` twice to send it to Neovim |
| `zz`, `zt`, `zb` | Put the current line in the middle, at the top or at the bottom of the screen |
| `Space u n` | Toggle relative line numbers |

### Return to a position

- After `gd` or a search, press `Ctrl+O` to go back and `Ctrl+I` or `Tab` to go forward. Run `:jumps` to inspect this window's jump list.
- Set a mark with `ma`. Type `'a` to go to the line or `` `a `` to go to the exact character. Use `mA` and `'A` to return from another file. Run `:marks` to list marks.
- Press `g;` and `g,` to visit older and newer changes in this buffer. Run `:changes` to see them.

## Build an edit

Choose an operator, then give it a motion or a piece of text. For example, `ciw` means change (`c`) inside (`i`) a word (`w`). Type the replacement and press `Esc`. Move to another word and press `.` to repeat the whole edit.

| Operator | With a motion | With a text object | Whole line |
| --- | --- | --- | --- |
| Change | `ct,` up to the comma | `ci"` inside quotes | `cc` |
| Delete | `df,` through the comma | `daw` a word with adjacent space | `dd` |
| Yank (copy) | `y$` to the end of the line | `yi(` inside parentheses | `yy` |
| Indent | `>j` this line and the next | `>ip` the paragraph | `>>` |
| Reindent | `=G` to the end of the file | `=ip` the paragraph | `==` |

Use `i` for the contents and `a` to include the surrounding characters. In `print("hello")`, put the cursor on `hello`. Type `ci"` to keep the quotes or `ca"` to replace them too. Try `di(` to leave `print()`.

| Keys | Action |
| --- | --- |
| `i`, `a`, `I`, `A` | Insert before or after the cursor, before the first nonblank character or at the end of the line |
| `o`, `O`, `gi` | Open a line below or above, or resume typing at the last insertion point in this file |
| `x`, `rX`, `~` | Delete a character, replace it with X or toggle its case |
| `D`, `C` | Delete or change to the end of the line |
| `3dd`, `2dw` | Delete three lines or two words |
| `ddp`, `:move -2`, `:move +1` | Swap this line with the next, move it up or move it down |
| `J`, `gJ` | Join the next line with or without inserting a space |
| `u`, `Ctrl+R`, `.` | Undo, redo, repeat the last change |
| In Insert mode, `Ctrl+W`, `Ctrl+P`, `Ctrl+N` | Delete the previous word, complete from earlier or later text |

### Edit several lines

Use `v` for characters, `V` for lines and `Ctrl+V` for a rectangular block. Press `o` to move the other end of the selection. Press `gv` to reselect it.

- Prefix three lines with `# `. Start on the first line and type `0`, `Ctrl+V`, `2j`, `I`, then `# ` and `Esc`. The other lines update when you leave Insert mode.
- Append a comma to three lines of different lengths. Type `0`, `Ctrl+V`, `2j$`, `A`, then `,` and `Esc`.
- Move three lines below the following line. Type `V2j`, then `:move '>+1`. Neovim supplies the selection range after you press `:`.

### Record a macro

Turn three lines of names into quoted strings. Start on the first line.

1. Press `qa` to record into register `a`.
2. Type `I"`, `Esc`, `A"`, `Esc`, then `j` to move down.
3. Press `q` to stop recording. Type `2@a` to run the macro on the next two lines.

Use `@@` to replay the last macro. Inspect the recording with `:reg a`.

## Search and replace

| Keys | Action |
| --- | --- |
| `/name`, `?name` | Search forward or backward. A capital letter makes the search case-sensitive |
| `/\Vfile.txt` | Find a literal dot. Escape a slash or backslash with `\` |
| `*`, `#` | Find the next or previous occurrence of the whole word under the cursor |
| `n`, `N` | Repeat the search in the same or opposite direction |
| `Esc` in Normal mode | Clear highlights and keep the search for `n` |
| `:s/old/new/g` | Replace all matches on this line |
| `:%s/old/new/gc` | Confirm each match in the file. Press `y`, `n`, `a` or `q` for yes, no, all or quit |
| `:'<,'>s/old/new/g` | Replace on the selected lines. Select with `V`, then press `:` and type `s/old/new/g` |
| `:g/^DEBUG/d` | Delete every line that starts with `DEBUG` |

To change a few occurrences, search with `/customer`. At the first match you want, type `cgnclient` and press `Esc`. Press `.` to change the next match. To choose a later match, press `n` until the cursor is on it, then press `.`. For a code symbol, try `grn` first.

## Copy and paste

Use Vim registers for edits inside Neovim. Ordinary deletes and changes leave the system clipboard alone.

| Keys | Action |
| --- | --- |
| `yy`, `yiw`, `p`, `P` | Yank a line or word, paste after or before the cursor |
| `"0p` | Paste the last ordinary yank, even after a delete |
| `"ayy`, `"ap` | Copy a line into register `a` and paste from it |
| `"_diw` | Delete a word without changing your registers |
| `:reg` | Inspect registers |
| `Space y y`, `Space y i w` | Copy a line or word to the system clipboard. Equivalent to `"+yy` and `"+yiw` |
| `Space y` in Visual mode | Copy the selection to the system clipboard |
| `Space p` | Paste the system clipboard after the cursor. In Visual mode, replace the selection |

To replace a word with one you copied earlier, yank with `yiw`, move to the target, then type `viw"0p`.

## Find files and switch buffers

A buffer holds the text of a file. A window shows one buffer at a time. Open a second file with `Space f f` and Enter. Press `Space b` to return to the first file. Its unsaved edits stay in memory.

| Keys | Action |
| --- | --- |
| `Space f f`, `Space f a` | Find project files. Use the second picker to include hidden and ignored files |
| `Space f g`, `Space f l` | Search for literal project text with ripgrep or filter lines in this buffer |
| `Space f b`, `Space b` | Pick any listed buffer or switch to the alternate buffer in this window |
| `Space e` | Toggle the netrw project tree. Enter expands a directory or opens a file beside the tree |
| `:e src/main.rs` | Open a path relative to `:pwd` |
| `:ls`, `:b main`, `:b 3` | List buffers, switch by a unique part of the name or by number |
| `:bn`, `:bp`, `:bd` | Next buffer, previous buffer, unload the current buffer and remove it from the list |
| `:w`, `:wa`, `:wq` | Save this file, save all changed files, save and close this window |
| `:q`, `:qa` | Quit this window or quit Neovim. Use `Space q` or `Space q a` for confirmation prompts |

Run `nvim .` to open Telescope in the current folder with a blank window behind it. Press `Esc` twice to close the picker, then `Space e` to open the project tree.

Project searches start at the nearest Git root, including a submodule. Outside Git they start in Neovim's working directory.

### Choose where a file opens

| In Telescope or Yazi | Result |
| --- | --- |
| Enter | Show the file in the current window |
| `Ctrl+V` | Open a vertical split |
| `Ctrl+X` | Open a horizontal split |
| `Ctrl+T` | Open a new tab |

In Telescope, type to filter. Use `Ctrl+J` and `Ctrl+K` to move down and up. Press `Esc` to leave the search field and `Esc` again to close the picker.

## Arrange windows and tabs

Use a split to compare two files. Use a tab to keep a separate window layout. For example, put the implementation and tests side by side in one tab and open documentation in another. The tab bar appears when you have more than one tab.

| Native keys | Shortcut | Action |
| --- | --- | --- |
| `Ctrl+W v`, `Ctrl+W s` | `Space w v`, `Space w h` | Split to the right or below |
| `Ctrl+W` then `h`, `j`, `k` or `l` | `Ctrl+H`, `Ctrl+J`, `Ctrl+K`, `Ctrl+L` | Move left, down, up or right |
| `Ctrl+W c`, `Ctrl+W o` | `Space w x`, `Space w o` | Close this split or keep only this window |
| `Ctrl+W =` | | Equalize split sizes |
| | Ctrl + arrow key | Adjust height or width by two rows or columns |
| `:tabnew`, `:tabclose`, `:tabonly` | `Space t n`, `Space t x`, `Space t o` | New tab, close this tab, keep only this tab |
| `gt`, `gT`, `3gt` | | Next tab, previous tab, tab three |

Closing a tab can leave modified buffers hidden. Check `:ls` for `+` beside unsaved buffers. Use `:wa` to save them. Use `:q` to exit the last window.

## Work through search results

The quickfix list keeps a set of file locations so you can visit each one without rerunning the search.

1. Press `Space f g` and type `TODO`. Press `Ctrl+Q` in Telescope to send the results to quickfix.
2. Press Enter on a result. Use `:cnext` and `:cprev` to move through the list.
3. Use `:cclose` to hide the list and `:copen` to reopen it. Use `:colder` to revisit the previous list.

To build a list from the command line, run `:vimgrep /TODO/gj **/*.lua`, then `:copen`. To run a command once per file in the list, use `:cfdo`. For example, `:cfdo %s/TODO/FIXME/ge` changes every `TODO` in those files. Review the modified buffers before saving.

## Navigate code

Mason installs Pyright for Python, rust-analyzer for Rust and TypeScript Language Server (`ts_ls`) for TypeScript and JavaScript. Any other server installed via `:Mason` is enabled automatically. Open a source file and run `:checkhealth vim.lsp` to check which server attached. Available actions depend on the server.

| Keys | Action |
| --- | --- |
| `gd`, `gD`, `gri` | Go to definition, declaration or implementation |
| `grr`, `grn`, `gra` | Find references, rename a symbol or choose a code action |
| `K`, `Ctrl+O` | Read documentation or jump back to the previous location |
| `[d`, `]d`, `Space d` | Previous diagnostic, next diagnostic or details at the cursor |
| `Space f m` | Format this file if the attached server supports formatting |

On a Danish Mac keyboard, keep right Option available for symbols. If brackets are awkward, type `:lua vim.diagnostic.jump({count=1})` for the next diagnostic or use `:lua vim.diagnostic.setqflist()` to list diagnostics.

## Review and commit changes

| Keys | Action |
| --- | --- |
| `Space g g` | Preview changed files in Telescope. Enter opens a file. Tab toggles staging |
| `Space g n`, `Space g p`, `Space g h` | Jump to the next or previous changed block, or preview it |
| `Space g s` | Open Fugitive status |
| `Space g d` | Compare this file with the staged version in a split |
| `Space g b`, `Space g l` | Show blame or this file's history |
| `Space g c` | Commit staged changes |

In Fugitive status, press `=` to inspect a diff, `s` to stage and `u` to unstage. Press `cc` to start a commit. Write the message and run `:wq` to finish. Use `g?` for help or `gq` to close the status view. To push, run `:Git push`.

## Browse files with Yazi

Use `Space z z` to open Yazi at the current file, `Space z p` for the project root or `Space z r` to resume. Yazi runs in a floating terminal.

| Inside Yazi | Action |
| --- | --- |
| `j`, `k`, `l`, `h` | Move down, up, into a folder or to its parent |
| Enter, `q` | Open the file in this window or quit the picker |
| Space, then Enter | Select files with Space and open the selection. For several files use `:args`, `:next` and `:previous` in Neovim |
| `Ctrl+S`, `Ctrl+Q` | Search with Telescope or send files to quickfix |
| `Ctrl+Y` | Copy the path relative to the project root, or the full path outside it |
| Tab, `F1` | Cycle through open files in Yazi or list the extra keys |

The [dotfiles Yazi config](https://github.com/romaklimenko/dotfiles/tree/main/yazi) also makes Enter descend into folders. If you press `Ctrl+G` inside Yazi, press `i` to resume input.

## Use a terminal

- Press `Space t t` to open a shell below the editor. Press `Ctrl+G` to leave terminal input, then `Space t t` to hide the shell. The same shortcut brings it back.
- Press `Space t v` or `Space t s` for a separate shell on the right or below.
- In the terminal window, use `i` to resume typing. `Ctrl+Space` also leaves terminal input if the terminal forwards it.

## Work in the Russian keyboard layout

You can leave the Russian layout on when you run a command. In Normal and Visual mode, press the same keys as in the Danish layout. Neovim reads a Cyrillic letter as the command on that key: `в` is on the `d` key, so `вв` deletes a line like `dd`.

| You press, in the Russian layout | Neovim reads |
| --- | --- |
| `вв`, `сшц`, `нн`, `з` | `dd`, `ciw`, `yy`, `p` |
| `Space ы`, `Space а а` | `Space s`, `Space f f` |
| `ю`, `б`, `Б` | `.`, `,`, `;` |
| `ё`, `Ё`, `№` (Shift+3) | `'`, `*`, `#` |
| `Ю` | `:` |

Insert mode types Russian as usual. A command that asks for a character takes it as typed: the `f` key, then `ы` jumps to the next `ы`. A search takes its text as typed too, so `/слово` finds `слово`.

After `:`, Neovim reads the first word as a command name. `:ц` turns into `:w` while you type it, and `:цй` into `:wq`. The rest of the line stays as you typed it, so `:e файл.txt` opens `файл.txt`.

Four things still need the Danish layout:

- Symbols that both layouts type, on different keys: `/`, `?`, `$`, `%`, `(`, `)`, `[`, `]`, `{` and `}`. The trap is Shift+7. It types `/` in the Danish layout and `.` in the Russian one, so in Normal mode it repeats your last change. Press `u` to undo that. In the Russian layout, `/` is the key to the right of `ю`.
- Latin text after the first word of a `:` command, such as the option in `:set number` and the flag in `:s/old/new/g`. With the flag typed as `п`, Neovim reports `E488: Trailing characters`.
- The answer to a question. `Space q` on a changed file asks `[Y]es, (N)o, (C)ancel`, and Neovim reads only those Latin letters.
- Yazi, which runs in its own terminal and reads its own keys.

The setting behind this is `'langmap'` in `lua/editor/langmap.lua`. The pairs follow the macOS layouts named Danish and Russian. Run `:help langmap` for the details.

## Look up a command

| Keys | Action |
| --- | --- |
| `Space f c`, `Space f h` | Open this cheat sheet read-only or search Neovim help |
| `Space f k`, `Space f p` | Search mapped keys or Ex commands |
| `:help text-objects`, `:help registers`, `:help quickfix` | Open a help topic. Close it with `:q` |
| `:verbose nmap gi` | Check where a Normal mode mapping was defined. Native commands can have no mapping |
| `Space r` | Source `init.lua` again. Restart Neovim to pick up removed mappings or changed Lua modules |

## Install and check the setup

Install Neovim 0.11.3 or newer, Git, ripgrep and a C compiler. Install Yazi for the floating file manager and a Nerd Font for icons. On macOS, use `brew install neovim git ripgrep yazi` and `xcode-select --install` if you need the compiler.

If you use the [dotfiles](https://github.com/romaklimenko/dotfiles) checkout, link its `nvim` directory to `~/.config/nvim`. For a standalone install on macOS or Linux, move any existing config aside before cloning.

```sh
git clone https://github.com/romaklimenko/nvim.git ~/.config/nvim
nvim --headless "+Lazy! restore" +qa
```

Run `:checkhealth` for dependencies, `:Mason` for language servers and `:Lazy` for plugins. The lockfile pins plugin versions. The setup uses Carbonfox, Treesitter highlighting and persistent undo. On Linux, install a clipboard provider for your display server if `Space y` fails.

To test from the configuration directory, run the following in a shell. The workflow test uses a private clipboard. The Yazi test needs both `yazi` and `ya` and a working local socket.

```sh
for test in tests/*.lua; do
  nvim --headless -u NONE -i NONE -l "$test" || break
done
```
