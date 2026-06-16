# 🧠 Cursor DeepSeek V4 Proxy

> **Fix Cursor's `reasoning_content` errors when using DeepSeek V4, eliminate false `Rate limit exceeded` messages, and keep AI Agent mode running reliably.**

[![GitHub stars](https://img.shields.io/github/stars/你的用户名/cursor-deepseek-v4-proxy?style=social)](https://github.com/你的用户名/cursor-deepseek-v4-proxy)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

---

## 📌 What problems does this project solve?

If you use DeepSeek V4 (Pro / Flash) in Cursor and frequently hit any of these errors:

* `Provider returned error: The reasoning_content in the thinking mode must be passed back to the API.`
* `User API Key Rate limit exceeded` (even when you still have quota left)
* `AI Model Not Found: deepseek-v4-pro` (background tasks reporting an invalid model name)
* Chat works on the first turn, then errors or cuts off on the second

**Stop wrestling with it — follow this guide and you'll be set in about 5 minutes.**

> ⚠️  **2026-05-14 fix**: Text-only models now automatically filter images, resolving 502 errors. See [Changelog](#changelog).

---

## ✨ Core features

* ✅ **Automatic caching & reasoning replay**: No more failures from missing `reasoning_content`.
* ✅ **Smart rate limiting**: Built-in token bucket to prevent burst traffic from exhausting free-tier limits.
* ✅ **Streaming support**: Cursor's typewriter-style rendering stays intact.
* ✅ **One-click startup scripts**: Works on Windows / macOS / Linux.
* ✅ **Transparent logs**: The terminal shows request status in real time for easier debugging.
* ✅ **Zero intrusion**: No need to modify Cursor itself — just change the Base URL.

---

## 🖥️ Supported environments

| Operating system | Supported |
| :--- | :--- |
| **Windows 10 / 11** | ✅ Yes |
| **macOS** | ✅ Yes |
| **Linux** | ✅ Yes |

> **Only requirement**: **Python 3.8** or higher (on install, make sure to check `Add Python to PATH`).

---

## 🚀 Step-by-step setup (beginner-friendly)

### Step 1: Download the project and install dependencies

1. Download the repo ZIP and extract it locally (**avoid Chinese characters in the path**).
2. Open a terminal in the extracted folder.
3. Run:
    ```bash
    pip install -r requirements.txt
    ```
    *If you see `pip is not recognized`, reinstall Python and check `Add to PATH`.*

> **Note**: On macOS/Linux, `start_proxy.sh` creates a `.venv` and installs dependencies automatically. Manual install is optional.

### Step 2: Start the local proxy + tunnel

You need a tunnel to get a public URL (Cursor blocks direct access to `localhost`).

#### 🪟 Windows
1. Make sure `cloudflared-windows-amd64.exe` is in the project folder (if not, download it from [Cloudflare releases](https://github.com/cloudflare/cloudflared/releases)).
2. Double-click **`start_proxy.bat`**.
3. Two windows will open. In the **tunnel window**, copy the `https://xxx.trycloudflare.com` URL.

#### 🍎 macOS / Linux
1. In a terminal, `cd` into the project directory and run:
    ```bash
    bash start_proxy.sh
    ```
2. Wait a moment, then copy the `https://xxx.trycloudflare.com` URL from the terminal output.

> ⚠️ **Important**: Keep the window open. The tunnel URL changes every restart, but stays valid as long as the process is running.

### Step 3: Configure Cursor

1. Open Cursor Settings: `Ctrl+Shift+P` (or `Cmd+Shift+P` on macOS) → type `Cursor Settings`.
2. Go to the **Models** tab.
3. In **"Override OpenAI Base URL"**, paste the tunnel URL and **append `/v1`**:
    * Example: `https://xxxxxx.trycloudflare.com/v1`
4. Enter your **DeepSeek API Key**.
5. **Enable the OpenAI API Key / BYOK toggle** (required — `settings.json` alone is not enough for chat).
6. Add custom model names: `deepseek-v4-pro` and `deepseek-v4-flash`.
7. **Fully quit and restart Cursor** (`Cmd+Q` on macOS, not just reload window).

---

## 🛡️ Fix "Model name not valid" errors

If Apply or background tasks fail, add this to your user settings:

1. `Ctrl+Shift+P` → `Preferences: Open User Settings (JSON)`.
2. Inside the top-level `{}`, add:
    ```json
    "cursor.models": {
        "deepseek-v4-pro": {
            "provider": "openai",
            "apiBase": "https://your-tunnel.trycloudflare.com/v1",
            "apiKey": "your-deepseek-api-key"
        },
        "deepseek-v4-flash": {
            "provider": "openai",
            "apiBase": "https://your-tunnel.trycloudflare.com/v1",
            "apiKey": "your-deepseek-api-key"
        }
    }
    ```
3. Save and restart Cursor.

---

## ❓ FAQ

<details>
<summary>🔁 What if the tunnel URL changes?</summary>
Every script restart generates a new URL. Copy the new one and update Cursor's Base URL and `cursor.models` `apiBase` values.
</details>

<details>
<summary>💸 Still seeing Rate limit exceeded?</summary>
DeepSeek's free tier has very low rate limits. Edit `proxy.py` and reduce the token bucket — change `TokenBucket(rate=5/60.0, capacity=5)` from `5` to something like `3` to throttle requests further.
</details>

<details>
<summary>🚫 Do I really need a tunnel? Can I use localhost?</summary>
Cursor blocks `localhost` for security reasons. Cloudflare Tunnel is the simplest free option that doesn't require account signup for quick tunnels.
</details>

<details>
<summary>🧪 Does the proxy hurt model quality?</summary>
In 99% of cases, no. The proxy only backfills the reasoning chain when the model "forgets" to return it, keeping conversations from breaking.
</details>

<details>
<summary>🧪 Why only 200k context instead of 1M?</summary>
That's Cursor's default limit, not a proxy limitation.

Cursor defaults to a 200k context window.
To use the model's 1M context, enable **Max Mode** in Cursor Chat:
Chat → Model Selector → Max Mode
</details>

<details>
<summary>🔧 Proxy crashes with ModuleNotFoundError?</summary>
Install dependencies first: `pip install -r requirements.txt`, or run `bash start_proxy.sh` which sets up a `.venv` automatically.
</details>

---

## ⚙️ Advanced customization

* **Change upstream API**: Edit `UPSTREAM_URL` in `proxy.py`.
* **Fixed domain**: If you own a domain, configure a Cloudflare named (persistent) tunnel.

<a name="changelog"></a>
## 🆕 Changelog

### 2026-05-14: Text-only model image compatibility fix

**Fix**
When Cursor (or other clients) send image content to `deepseek-v4-pro` (a text-only model), the proxy now strips `image_url` blocks and keeps only text. If a message is image-only, it's replaced with placeholder text so the model never receives empty content.
This resolves 502 errors from DeepSeek returning `"unknown variant image_url, expected text"`.

**Additional improvements**

- Upstream errors are returned as structured JSON instead of raw/unparseable responses.
- Image filtering does not affect the reasoning cache (`reasoning_content`); historical message handling remains normal.

------

### Acknowledgements

Thanks to [@BG-ah](https://github.com/BG-ah) for reporting rate-limit issues in Issue [#4](https://github.com/wustghj/cursor-deepseek-v4-proxy/issues/4), and [@CH-nolyn](https://github.com/CH-nolyn) for the discussion. Your feedback drove this compatibility fix and made the proxy more stable with text-only models.

------

> 💡 **Tip**: To actually process images, switch the request `model` to a multimodal model like `deepseek-chat` and ensure your DeepSeek account has the required permissions.
