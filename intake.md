# Cularis — Product Brief

**Project ID:** restaurant-watchlist-2026-02-24-2332
**Date:** 2026-02-25T00:05:00-06:00
**Source:** research-lead:agent:research-lead:20260224-restaurants-1
**Domain:** cularis.com (available ✅)

---

## What It Does

Cularis is a professional restaurant knowledge base for iOS — a dedicated research corpus for food writers, restaurant critics, culinary newsletter authors, and concierge staff who track hundreds of restaurants as a professional activity. Think Notion for restaurants, but purpose-built with domain-specific fields and professional export.

## Problem

Food writers, restaurant critics, and culinary newsletter authors manage 200–1,000+ restaurant saves as part of their professional work — but have no dedicated tool for it. They cobble together Notion databases (requiring hours of manual setup), Airtable spreadsheets, or generic Apple Notes — none of which offer restaurant-specific fields (coverage status, source attribution, cuisine, editorial notes) or professional export formats (Markdown, CSV for newsletter drafts). Casual users face a parallel but lighter version of this problem: restaurant saves in Google Maps, Instagram, and Notes accumulate into unusable graveyards because no tool preserves *why* a restaurant was saved or surfaces it at the right moment.

## Target Users

**Primary:** Food writers, restaurant critics, culinary newsletter authors (Substack food beat), hotel concierge staff, and culinary travel influencers who track 200–1,000+ restaurants professionally. Attribute: they already spend 3–5 hours setting up and maintaining custom Notion databases because no better tool exists. Tight, communicative community — IACP, food Twitter, Substack food vertical.

**Secondary:** Serious food-obsessed consumers who discover restaurants through TikTok, newsletters, and friends and want more than a cluttered Google Maps "Want to Go" list.

## Core Features (MVP)

- **Restaurant record with professional fields** — name, cuisine, neighborhood, city, coverage status (want-to-visit / visited / reviewed / published), source attribution (who told me, which issue, which platform), editorial notes, date saved
- **Rich tagging and filtering** — filter by cuisine, city, neighborhood, status, source, tags; full-text search across notes
- **Professional export** — Markdown export for newsletter drafts ("The 5 ramen spots I'm covering this quarter"), CSV export for spreadsheet workflows, PDF list view
- **Source tracking** — every save attributes who/where the recommendation came from (friend, newsletter, Instagram, press trip)
- **Bulk management** — designed for 500+ records with no performance degradation; batch tag, batch status update
- **iCloud/Supabase sync** — seamless iPhone ↔ iPad sync for professionals who work across devices

## Business Model

Subscription: $19.99/month or $149/year (B2C prosumer)

Free tier: up to 50 restaurant records (full feature access, no export)
Pro tier: unlimited records, all export formats, bulk operations, priority support

Revenue target: 200 paying professionals × $149/yr = **$29,800 ARR Year 1** (conservative); 200 × $239/yr = $47,800 ARR (if monthly conversion dominates)

## Tech Stack

**Platform:** iOS (Swift/SwiftUI) — iPad companion optional
**Backend:** Supabase (Postgres with full-text search, auth, file storage for exports)
**Auth:** Supabase Auth (email + Apple Sign-In)
**Analytics:** Firebase Analytics
**Payments:** RevenueCat (App Store subscription management)

No external restaurant data API required at MVP — users provide their own restaurant records. Google Places API optional for autocomplete/geocoding on save (moderate cost, well-documented).

## Platform & Scope

**Platform:** iOS (iPhone primary, iPad stretch)
**Estimated stories:** 42–52
**Story breakdown:**
- Data model + Supabase schema: 4 stories
- Restaurant record CRUD (professional fields): 8 stories
- Tagging + filtering + search: 8 stories
- Export (Markdown, CSV, PDF): 6 stories
- Bulk operations (batch tag, batch status): 4 stories
- Source attribution system: 4 stories
- RevenueCat paywall (free/pro tiers): 4 stories
- iPhone/iPad sync + UI: 4 stories
- Polish + performance (500+ records): 4 stories
- App Store submission prep: 2 stories

## Notes

**Why the commodity solution fails:** Truffle ("Letterboxd for restaurants") has 318 App Store ratings after 4 years with the exact same pitch. The problem is not product quality — Truffle is well-rated. The problem is that casual users won't pay for a restaurant list, and they have Google Maps for free. Cularis escapes this by targeting the *professional* who has proven WTP ($19.99/mo) and a business reason to pay.

**Competitive moat:** The food media professional community is small (~5,000–10,000 US food writers and culinary influencers), tight, and communicative. A Product Hunt launch + 5 credible food writer endorsements reaches most of the TAM. Zero direct competitors exist on iOS for this segment.

**iOS-only risk:** Professional workflows often involve desktop. An iOS-first approach limits use during writing sessions. Mitigation: CSV/Markdown export creates a bridge to the desktop; iPad app addresses the larger-screen use case.

**Three-option context:** Quinn identified two strong consumer alternatives if operator prefers the B2C consumer angle:
- **Whisper (76/100):** OS-layer zero-habit restaurant recall — share sheet save, geofence/widget recall, no new app habit required
- **The Oracle (72/100):** No-list architecture — surfaces one restaurant at a time based on context, never shows a graveyard list

**Quinn Scores:** Problem 46/100 (commodity watchlist rejected) · Cularis/Reservoir solution 77/100 (viable as prosumer professional tool)

**App Store name:** Cularis — Restaurant Research & Notes
**Domain:** cularis.com ✅ available | cularis.io ✅ available
