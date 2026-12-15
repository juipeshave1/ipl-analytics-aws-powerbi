# What you do next, in order

**Your Claude page is a preview, not your final site.** Two ways to make it yours (pick A, or do both):

## A. Fastest: live in 15 minutes with GitHub Pages
1. Create a GitHub account. New repository named `yourusername.github.io` (public).
2. Upload `portfolio-site/index.html` to it. In Settings -> Pages, set the branch to `main`.
3. Your site is live at `https://yourusername.github.io`. Put this link on LinkedIn and your resume today.

## B. Premium: rebuild it in Framer (the polished version)
1. Sign up at framer.com, create a project, pick a blank canvas.
2. Open the Claude preview next to Framer and recreate section by section. Keep: fog-grey background (#F3F5F7), navy text (#17202B), teal accent (#1F6F78), rose line (#B5546B). Fonts: **Newsreader** for headings, **Hanken Grotesk** for body (both are in Framer's Google font list).
3. Use Stacks for layout, a max width of 900 px, 24 px page padding, and make the hero line an SVG with a "draw" effect (Framer: Effects -> Path draw).
4. Copy text from `portfolio-site/index.html`. Add a **Dashboard** project page with Embed -> paste the Power BI "Publish to web" iframe.
5. Set a custom domain (yourname.dev, about 10 USD/year) or use the free framer.website subdomain. Turn on SEO title and description, publish.
*Shortcut:* Framer has an **Embed** component that can host raw HTML, so you can paste the whole `index.html` in as a stop-gap while you rebuild.

## C. GitHub (needed for both)
1. Create ONE repo called `ipl-analytics-aws-powerbi`. Upload everything in this kit (skip `data/raw/` and `data/ipl.db`; they are rebuilt by the script).
2. Add screenshots to `docs/` (dashboard pages, Step Functions graph, Athena result) and show them in the README with `![](docs/dashboard.png)`.
3. Pin the repo on your profile. Write a profile README: one line on who you are plus links.
4. Replace every `#` link on your site with the real GitHub / dashboard / LinkedIn URLs.

## Your order of work this week
Day 1: run the ETL locally. Day 2: build the Power BI model and measures. Day 3: dashboard pages and the Performance Analyzer before/after. Day 4: AWS deploy and screenshots. Day 5: GitHub, site, LinkedIn. Day 6-7: practise the cheat sheet out loud.
