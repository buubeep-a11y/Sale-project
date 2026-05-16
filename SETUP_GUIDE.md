# SteelFlow - Complete Setup Guide

## 📋 Project Overview
SteelFlow is a sales report system for steel factory with:
- **Frontend**: HTML/React (single-page app)
- **Database**: Supabase (PostgreSQL)
- **Hosting**: Vercel
- **Repository**: GitHub (buubeep-a11y/Sale-project)

## 📁 Files in This Project

| File | Purpose |
|------|---------|
| `index.html` | Main application (React app) |
| `vercel.json` | Vercel deployment config |
| `supabase_migration.sql` | Database schema setup |
| `products_template.csv` | Product data template (CSV) |
| `products_template.xlsx` | Product data template (Excel) |
| `customers_template.csv` | Customer data template (CSV) |
| `customers_template.xlsx` | Customer data template (Excel) |

## 🚀 Step-by-Step Setup

### Step 1: Push Code to GitHub

If you haven't pushed yet:

```bash
cd "D:\Sale project"
git push -u origin master
```

**If authentication fails**, use one of these:

**Option A: Personal Access Token (Recommended)**
1. Go to https://github.com/settings/tokens
2. Generate new token (classic) with `repo` scope
3. Run: `git push -u origin master`
4. Username: `buubeep-a11y`
5. Password: paste your token

**Option B: GitHub CLI**
```bash
gh auth login
git push -u origin master
```

### Step 2: Setup Supabase Database

1. Go to https://supabase.com/dashboard
2. Open your project
3. Click **SQL Editor** (left sidebar)
4. Click **New Query**
5. Open `supabase_migration.sql` from this folder
6. Copy ALL content and paste into SQL Editor
7. Click **Run** (or Ctrl+Enter)
8. Verify with these queries:
   ```sql
   SELECT COUNT(*) FROM products;  -- Should show 21
   SELECT COUNT(*) FROM customers; -- Should show 15
   ```

### Step 3: Deploy to Vercel

**Option A: Auto-deploy from GitHub (Easiest)**
1. Go to https://vercel.com/dashboard
2. Click **Add New** → **Project**
3. Import `buubeep-a11y/Sale-project`
4. Click **Deploy**
5. Future pushes to GitHub auto-deploy ✨

**Option B: Manual Deploy via CLI**
```bash
npm install -g vercel
cd "D:\Sale project"
vercel --prod
```

### Step 4: Update Existing Vercel Deployment

If you already have it on Vercel:
1. Just push to GitHub: `git push origin master`
2. Vercel auto-deploys within 1-2 minutes
3. Check status at https://vercel.com/dashboard

## 📊 Updated Product Schema

### Products Table Columns:
| Column | Type | Example |
|--------|------|---------|
| `code` | Text | RB-DB12-SD40 |
| `name` | Text | Deformed Bar DB12 |
| `grade` | Text | SD40 |
| `size` | Text | 12mm |
| `length` | Text | 12m |
| `unit` | Text | kg |
| `price_per_kg` | Number | 24.6 |
| `stock_qty` | Number | 186200 |
| `min_stock` | Number | 60000 |
| `category` | Text | Rebar |

### Customers Table Columns:
| Column | Type | Example |
|--------|------|---------|
| `code` | Text | C-0001 |
| `name` | Text | Bangkok Construction Co. |
| `phone` | Text | 02-555-1842 |
| `address` | Text | 123 Sukhumvit Road... |

## 💡 How to Add More Data

### Using Excel Templates:
1. Open `products_template.xlsx` or `customers_template.xlsx`
2. Add new rows with your data
3. Save as **CSV** format (File → Save As → CSV UTF-8)
4. Open your deployed app
5. Go to **Data Import** page
6. Upload the CSV file
7. Click **Save to Supabase**

### Important Notes:
- Always use **kg** as unit for all products
- `stock_qty` and `min_stock` must be in kg
- `price_per_kg` is the price per 1 kilogram
- `code` must be unique

## 🔧 Troubleshooting

### Page not showing in English?
- Hard refresh: **Ctrl+F5** (clear cache)
- Check Vercel deployment is latest
- Clear localStorage: F12 → Application → Local Storage → Clear

### Supabase data not loading?
- Verify API keys in `index.html`
- Check RLS policies in Supabase
- Open browser console (F12) to see errors

### Import not working?
- Make sure CSV columns match exactly: `code,name,grade,size,length,unit,price_per_kg,stock_qty,min_stock,category`
- Save CSV as UTF-8 to avoid character issues
- First row must be headers

## 🌐 Important URLs

- **GitHub Repo**: https://github.com/buubeep-a11y/Sale-project
- **Supabase Dashboard**: https://supabase.com/dashboard
- **Vercel Dashboard**: https://vercel.com/dashboard

## ✅ Quick Checklist

- [ ] Code pushed to GitHub
- [ ] Supabase migration SQL executed
- [ ] Products and customers tables populated
- [ ] Vercel project deployed
- [ ] App opens and shows data
- [ ] CSV import working
- [ ] All UI in English

## 🎯 What Changed (vs Previous Version)

✅ **Product fields added**: `grade`, `size`, `length`
✅ **All units = kg** (was: ton, pcs, sheet)
✅ **Field renamed**: `sku` → `code`, `stock` → `stock_qty`, `price` → `price_per_kg`
✅ **21 products** with complete specifications
✅ **Excel templates** for easy data entry
✅ **Full English** interface
