# Recording script

- **🟢 SAY** = speak
- **🟠 DO** = click or point. Do not read.

**Why this order:** problem and app → the website → collector + 5 fields → self-heal (main proof) → GitHub.

⚪ NOTE — 3 tabs: Flutter (Developer details open) · Shopalto headphones · GitHub. Start on Flutter. Do not click other products, Run collector, or View source page.

---

# 1. Flutter — hello (what I built)

### 🟠 DO
Stay on Live scrape. Headphones. Developer details open.

### 🟢 SAY

Hi, I'm Kasim. I built Scrape Intelligence for the Scrape-Verse hackathon with Bright Data.

The idea is simple. I scrape a product page. I take the name, price, image, and other details.

The problem is, websites keep changing. Then some data is missing, and the scraper can break.

So I use one Bright Data collector. If some fields are missing, Bright Data can heal it and get the data again. Same collector. No need to make a new one.

Then I built this Flutter app on top. It takes that data and shows it as a product card.

So Bright Data handles the website changes. My app just shows the data in a simple way.

### 🟠 DO
Click the Shopalto tab.

---

# 2. Shopalto — the page

### 🟠 DO
Point at the URL, then the product name.

### 🟢 SAY

This is the page I scrape. Shopalto. Aurora Wireless Headphones.

Anyone can open it. No login. This site is not in Bright Data library, so I made my own scraper. Same page for create, run, and heal.

### 🟠 DO
Click back to Flutter.

---

# 3. Flutter — collector and result

### 🟠 DO
Point at Collector ID.

### 🟢 SAY

This is my collector ID. c_mt0e2taf22tsir2jsj. I made it only one time. Same ID always.

### 🟠 DO
Point at Collected 5 fields, then the product card.

### 🟢 SAY

This green part means we already have five fields. This is the saved result. Not a live run.

### 🟠 DO
Point at POST / GET.

### 🟢 SAY

This is how the Flutter app talks to Bright Data.

POST means: start the scrape now.

GET means: bring the data back.

The key stays on my computer. I only use it if I run a live scrape. It is not inside the app. It is not on GitHub.

### 🟠 DO
Click Self-heal at the top.

---

# 4. Self-heal — main proof

### 🟢 SAY

This is Self-heal. This is the main part of the hackathon.

### 🟠 DO
Point at step 1 and 2.

### 🟢 SAY

First I asked only for name and price. First run gave only those two.

### 🟠 DO
Point at step 3 and 4.

### 🟢 SAY

Then I healed it. Same ID. I said also take description, photo, and rating. Then I saved it.

### 🟠 DO
Point at BEFORE, then AFTER.

### 🟢 SAY

Before, two fields. After, five fields. These three are new. Same collector ID. I did not change the Flutter code.

### 🟠 DO
Click View raw JSON. Point at it.

### 🟢 SAY

This is the JSON. Same headphones page. Five fields.

### 🟠 DO
Click the GitHub tab.

---

# 5. GitHub

### 🟠 DO
Show the repo. Point at README npx commands. Do not point at YOUR_TOKEN.

### 🟢 SAY

Code is on GitHub. kasim121, scrape-intelligence.

README has the commands. I used npx. I did not install CLI on my machine. Create, run, heal — same collector ID.

That's it. Thank you.

### 🟠 DO
Stop recording.

---

⚪ NOTE — if you freeze: skip GitHub. End on Self-heal.

⚪ NOTE — submit: Unlisted YouTube or Drive. https://www.wemakedevs.org/hackathons/scrape-verse Repo: https://github.com/kasim121/scrape-intelligence Deadline: 23 August.
