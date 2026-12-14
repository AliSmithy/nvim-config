[English](README.md) | **فارسی**

# تنظیمات Neovim (تم Catppuccin Mocha)

یک پیکربندی تمیز و ماژولار برای **Neovim** که برای کسانی که از **VS Code / Cursor** می‌آیند آشنا و راحت است، به همراه اسکریپت نصب یک‌مرحله‌ای برای لینوکس.

این پوشه منبع اصلی تنظیمات است: مسیر `~/.config/nvim` به پوشهٔ `./nvim` لینک (symlink) می‌شود، بنابراین هر تغییری که اینجا بدهید بلافاصله روی Neovim شما اعمال می‌شود.

![پیش‌نمایش تنظیمات Neovim](assets/screenshot.png)

## ویژگی‌های کلیدی

- **میانبرهای مشابه VS Code:** ذخیره با `Ctrl+S`، جستجوی فایل با `Ctrl+P`، باز/بسته کردن نوار کناری با `Ctrl+B`، جستجو در فایل با `Ctrl+F`، کامنت با `Ctrl+/`، تغییر نام نماد با `F2`، رفتن به تعریف با `F12` و تایید پیشنهادها با `Tab` یا `Enter`.
- **رابط کاربری Catppuccin Mocha:** نوار وضعیت (`lualine`)، تب‌های بالا (`bufferline`)، راهنمای میانبرها (`which-key`)، خطوط راهنمای تورفتگی (indent guides)، آیکون فایل‌ها و اسکرول‌بار سمت راست (`satellite.nvim`) با نشانگرهای git و خطاها.
- **پشتیبانی LSP، تکمیل خودکار و فرمت کد:** `mason.nvim`، `nvim-lspconfig`، `blink.cmp`، `conform.nvim` و `nvim-treesitter` (شاخهٔ `main`).
- **ذخیرهٔ نشست (Session) برای هر پوشه:** اجرای `nvim` بدون آرگومان، فایل‌های باز، پنجره‌ها و درخت فایل همان پوشه را از آخرین بار بازیابی می‌کند (برای حذف نشست پوشهٔ فعلی: `:SessionDelete`).
- **بارگذاری خودکار تغییرات بیرونی:** تغییرات فایل‌ها و git که بیرون از Neovim انجام شوند (مثلاً با دستورات git، ادیتورهای دیگر یا ایجنت‌های هوش مصنوعی) به‌طور خودکار شناسایی و بازخوانی می‌شوند.
- **بدون دستکاری فونت ترمینال:** فقط آیکون‌های Nerd Font از طریق `fontconfig` به‌عنوان fallback نصب می‌شوند تا فونت اصلی ترمینال شما تغییر نکند.

## پیش‌نیازها

- **سیستم‌عامل:** لینوکس (`x86_64` یا `arm64`) — تست‌شده روی دبیان ۱۳ (trixie) و اوبونتو.
  - روی دبیان/اوبونتو اسکریپت `./install.sh` بسته‌های سیستمی را خودکار با `apt` نصب می‌کند.
  - روی توزیع‌های دیگر لینوکس (Arch، Fedora و غیره)، پیش‌نیازها (`git`، `curl`، `unzip`، `tar`، `gcc`، `make`، `ripgrep`، `fd`، `nodejs`، `npm`، `fontconfig` و `xclip` روی X11 یا `wl-clipboard` روی Wayland) را دستی نصب کنید و سپس `./install.sh --no-apt` را اجرا نمایید.
  - روی **Wayland**، بستهٔ `wl-clipboard` را نصب کنید تا اشتراک کلیپ‌بورد سیستم (`unnamedplus`) کار کند.
- **نسخهٔ Neovim:** نسخهٔ `0.11` به بالا (اسکریپت نصب به‌طور خودکار آخرین نسخهٔ پایدار را در `~/.local/opt` نصب می‌کند).

## شروع سریع

```bash
git clone https://github.com/AliSmithy/nvim-config.git
cd nvim-config

./install.sh            # نصب کامل: بسته‌های apt (با sudo)، Neovim، فونت آیکون، پلاگین‌ها، پارسرها و LSPها
./install.sh --no-apt   # بدون اجرای apt (برای توزیع‌های غیردبیانی یا زمانی که دسترسی sudo ندارید)
./install.sh --fresh    # تعمیر نصب خراب: از ~/.local/{share,state}/nvim و ~/.cache/nvim بکاپ می‌گیرد
                        # و همه چیز را از نو نصب می‌کند (قابل ترکیب با --no-apt)
```

مطمئن شوید `~/.local/bin` در `$PATH` شما قرار دارد (اگر در ترمینال جدید دستور `nvim` پیدا نشد، خط `export PATH="$HOME/.local/bin:$PATH"` را به `~/.bashrc` یا `~/.zshrc` اضافه کنید). سپس یک ترمینال جدید باز کرده و اجرا کنید:

```bash
nvim
```

### حذف یا بازگرداندن تنظیمات قبلی

```bash
./install.sh --uninstall        # حذف لینک ~/.config/nvim (و بازگردانی آخرین ~/.config/nvim.bak-* در صورت وجود)
                                # و پاک کردن ~/.local/{share,state}/nvim و ~/.cache/nvim
./install.sh --uninstall --all  # علاوه بر موارد بالا، فایل اجرایی Neovim، ابزار tree-sitter-cli و فونت آیکون را هم حذف می‌کند
```

هیچ‌کدام از این دستورات پوشهٔ همین مخزن یا بسته‌های سیستمی `apt` را حذف نمی‌کنند.

## ساختار پوشه‌ها

```
install.sh                 اسکریپت نصب یک‌مرحله‌ای (قابل اجرای مجدد بدون مشکل)
README.md                  راهنمای انگلیسی
README.fa.md               راهنمای فارسی (همین فایل)
AGENTS.md                  یادداشت‌ها برای ایجنت‌های هوش مصنوعی توسعه‌دهندهٔ این مخزن
LICENSE                    لایسنس MIT
.gitignore                 نادیده گرفتن فایل‌های موقت ادیتور و سیستم‌عامل
assets/                    اسکرین‌شات‌ها برای فایل‌های راهنما
nvim/                      پوشهٔ اصلی تنظیمات (لینک‌شده به ~/.config/nvim)
  init.lua                 تنظیم کلید Space به‌عنوان leader و بارگذاری ماژول‌های config.*
  lazy-lock.json           نسخه‌های ثابت‌شدهٔ پلاگین‌ها (برای نصب یکسان در سیستم‌های مختلف)
  lua/config/
    options.lua            تنظیمات ادیتور و نحوهٔ نمایش خطاها (diagnostics)
    keymaps.lua            میانبرهای سراسری (میانبرهای سبک VS Code در ابتدای فایل)
    autocmds.lua           هایلایت متن کپی‌شده؛ بارگذاری خودکار فایل‌ها و درخت پوشه پس از تغییرات بیرونی
    lazy.lua               نصب و راه‌اندازی lazy.nvim و بارگذاری lua/plugins/*
    session.lua            ذخیره و بازیابی نشست برای هر پوشه (فایل‌های باز، پنجره‌ها، درخت فایل)
  lua/plugins/             یک فایل برای هر قابلیت، هرکدام یک spec برای lazy.nvim برمی‌گرداند
    colorscheme.lua        تم catppuccin (حالت mocha)
    ui.lua                 lualine، bufferline (تب‌ها)، which-key، خطوط تورفتگی، آیکون‌ها
    explorer.lua           nvim-tree با رفتار کلیدهای چپ/راست مشابه VS Code
    telescope.lua          جستجوی سریع (فایل‌ها، متن پروژه، بافرها و ...)
    treesitter.lua         nvim-treesitter (شاخهٔ main) + لیست پارسرها
    lsp.lua                mason + mason-lspconfig + nvim-lspconfig، میانبرهای LSP و conform
    completion.lua         تکمیل خودکار blink.cmp (تایید با Tab یا Enter)
    editor.lua             بستن خودکار پرانتزها، gitsigns (و میانبرهای تغییرات git)، ترمینال toggleterm
    scrollbar.lua          satellite.nvim (نشانگرهای git، خطاها و جستجو در سمت راست)
```

## اسکریپت `install.sh` دقیقاً چه کار می‌کند؟

1. *(در صورت نبود `--no-apt`)* بسته‌های `git curl unzip tar gcc make ripgrep fd-find xclip fontconfig` (و در صورت نبود `npm`، بسته‌های `nodejs` و `npm`) را با `apt` نصب می‌کند و `fdfind` را به `~/.local/bin/fd` لینک می‌کند.
2. آخرین نسخهٔ پایدار Neovim را در `~/.local/opt/nvim-linux-<arch>` دانلود و به `~/.local/bin/nvim` لینک می‌کند.
3. ابزار `tree-sitter-cli` را با `npm -g --prefix ~/.local` نصب می‌کند (مورد نیاز `nvim-treesitter` شاخهٔ `main`).
4. فونت «Symbols Nerd Font» (فقط آیکون‌ها) را در `~/.local/share/fonts/NerdFontsSymbolsOnly` نصب و fallback آن را در `fontconfig` تنظیم می‌کند تا فونت ترمینال دست‌نخورده بماند.
5. از تنظیمات فعلی `~/.config/nvim` در `~/.config/nvim.bak-<timestamp>` بکاپ می‌گیرد و `./nvim` را به آن لینک می‌کند.
6. Neovim را به‌صورت headless اجرا می‌کند تا پلاگین‌ها را دقیقاً طبق `lazy-lock.json` بازیابی کرده، پارسرهای Treesitter و سرورهای LSP پیش‌فرض را با Mason نصب کند.

## کلیدهای میانبر

کلید `Space` نقش کلید راهنما (leader) را دارد — کافی است `Space` را بزنید و کمی صبر کنید تا منوی میانبرها با `which-key` نمایش داده شود.

| کلید | عملکرد |
|---|---|
| `Ctrl+S` | ذخیرهٔ فایل |
| `Ctrl+P` / `Space Space` | پیدا کردن فایل |
| `Space f f` | پیدا کردن فایل (شامل فایل‌های مخفی) |
| `Ctrl+F` | جستجو در فایل فعلی (سپس `n` / `N` برای بعدی / قبلی) |
| `Space f g` | جستجوی متن در کل پروژه |
| `Space f b` | لیست فایل‌های باز (تب‌ها) |
| `Space f r` | فایل‌های اخیر |
| `Space f d` | لیست خطاها و هشدارها (diagnostics) |
| `Space f k` | جستجو در کلیدهای میانبر |
| `Ctrl+B` | باز/بسته کردن درخت فایل‌ها (Explorer) |
| `Space e` | نمایش فایل فعلی در درخت فایل‌ها |
| `Right` / `l` *(در درخت فایل)* | باز کردن پوشه، ورود به پوشهٔ باز، پیش‌نمایش فایل |
| `Left` / `h` *(در درخت فایل)* | بستن پوشه یا رفتن به پوشهٔ والد (در ریشهٔ پروژه متوقف می‌شود) |
| `Shift+L` / `Shift+H` | تب بعدی / قبلی |
| `Space x` | بستن تب فعلی |
| `Space q` | خروج از Neovim (در صورت وجود تغییرات ذخیره‌نشده سوال می‌پرسد) |
| `Space w` | ذخیرهٔ فایل |
| `Ctrl+/` | کامنت / آن‌کامنت کردن |
| `Alt+J` / `Alt+K` | جابه‌جایی خط یا بخش انتخاب‌شده به پایین / بالا |
| `Ctrl+\` | باز/بسته کردن ترمینال داخلی |
| `] h` / `[ h` | پرش به تغییر بعدی / قبلی git |
| `Space g p` | پیش‌نمایش تغییر git روی خط فعلی |
| `Space g r` | برگرداندن (undo) تغییر git روی خط فعلی |
| `Space g b` | نمایش git blame برای خط فعلی |
| `Tab` یا `Enter` | تایید پیشنهاد تکمیل خودکار |
| `F12` یا `gd` | رفتن به تعریف (Go to definition) |
| `Shift+F12` یا `gr` | نمایش مراجع (References) |
| `F2` یا `Space c r` | تغییر نام نماد (Rename) |
| `K` | نمایش مستندات (Hover docs) |
| `Space c d` | نمایش جزئیات خطای خط فعلی |
| `Ctrl+.` یا `Space c a` | اقدامات کد / اصلاح سریع (Code action) |
| `Alt+Shift+F` یا `Space c f` | فرمت کردن فایل |
| `Ctrl+H/J/K/L` | جابه‌جایی بین پنجره‌های تقسیم‌شده (splits) |

دستورات کاربردی: `:Lazy` (مدیریت پلاگین‌ها)، `:Mason` (مدیریت سرورهای LSP)، `:SessionDelete` (حذف نشست پوشهٔ فعلی)، `:checkhealth` (بررسی سلامت نصب).

## شخصی‌سازی

- **تغییر حالت تم:** مقدار `flavour` را در `nvim/lua/plugins/colorscheme.lua` تغییر دهید (`latte`، `frappe`، `macchiato`، `mocha`).
- **شماره‌خط نسبی:** مقدار `o.relativenumber = true` را در `nvim/lua/config/options.lua` فعال کنید.
- **افزودن پلاگین جدید:** یک فایل جدید در `nvim/lua/plugins/<name>.lua` بسازید که spec مربوط به `lazy.nvim` را برگرداند.
- **افزودن سرور زبان (LSP):** نام سرور را به `ensure_installed` در `nvim/lua/plugins/lsp.lua` (و در صورت تمایل به خط `MasonInstall` در `install.sh`) اضافه کنید، یا به‌صورت تعاملی از طریق `:Mason` نصب نمایید.
- **افزودن پارسر Treesitter:** نام زبان را به لیست `nvim/lua/plugins/treesitter.lua` (و `install.sh`) اضافه کنید.
- **نمایش متن فارسی/عربی:** گزینهٔ `o.arabicshape = false` در `nvim/lua/config/options.lua` باعث می‌شود ترمینال‌های مبتنی بر VTE (مثل GNOME و XFCE Terminal) چسباندن حروف فارسی را درست انجام دهند؛ اگر از ترمینالی بدون shaping داخلی استفاده می‌کنید، آن را روی `true` بگذارید.
- **بررسی خودکار تغییرات بیرونی:** فایل `nvim/lua/config/autocmds.lua` هر ۲ ثانیه `checktime` و بازخوانی `nvim-tree` را اجرا می‌کند. اگر روی مخازن بسیار بزرگ کار می‌کنید، می‌توانید بازهٔ زمانی آن را افزایش دهید یا تایمر را حذف کنید.
- **نکته دربارهٔ `Ctrl+F`:** برای شباهت به VS Code، کلید `Ctrl+F` از اسکرول صفحه در Vim به جستجو در فایل (`/`) تغییر داده شده است. اگر رفتار پیش‌فرض Vim را ترجیح می‌دهید، آن را در `nvim/lua/config/keymaps.lua` ویرایش کنید.

## لایسنس

[MIT](LICENSE)
