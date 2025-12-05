# NLP System - Quick Start Guide

## ⚡ 30-Second Setup

### Step 1: Verify Dependencies
```bash
cd analytics
python test_system.py
```
Should show all ✅ PASS

### Step 2: Start Flask Server
```bash
cd analytics
python api.py
```
Should show:
```
 * Running on http://127.0.0.1:5000
```

### Step 3: Test It
1. Open browser: `http://localhost/Pagsuyuin/student/dashboard`
2. Look for "Recommended for You" section
3. Should show matched jobs with match scores

---

## 🔥 Common Tasks

### View Matched Jobs for Student
```bash
curl -X GET http://localhost/Pagsuyuin/student/matchedJobs
```

### Retrain Model (after adding new jobs)
```bash
cd analytics
python train_model.py
```

### Check System Health
```bash
cd analytics
python test_system.py
```

### View API Logs
Keep Flask window open to see real-time logs when students access dashboard

---

## 📋 Checklist Before Going Live

- [ ] Flask server running on port 5000
- [ ] `.env` file configured with database credentials
- [ ] Model files exist in `analytics/models/`
  - `skill_matcher.joblib`
  - `vectorizer.joblib`
- [ ] Database has open jobs (`job_post.status = 'open'`)
- [ ] Students have skills assigned (`student_skills` table)
- [ ] Dashboard loads "Recommended for You" section
- [ ] Match scores display with color coding
- [ ] No errors in browser console
- [ ] No errors in Flask terminal

---

## 🛠️ Troubleshooting

### "Connection refused" Error
**Problem:** API not responding
**Solution:** Start Flask: `python api.py`

### "No matched jobs" Shown
**Problem:** Model not trained or no matching skills
**Solution:** 
1. Run `python train_model.py`
2. Verify student has skills in database
3. Check database has open jobs

### "Match scores not showing"
**Problem:** API responding but data not rendering
**Solution:**
1. Check browser console for JS errors
2. Verify API token matches between PHP and Python
3. Check Flask logs for API errors

### Model Files Missing
**Problem:** `models/` directory is empty
**Solution:** Run `python train_model.py`

---

## 📊 What to Monitor

- **Flask Server**: Keep running, watch for errors
- **Database**: Ensure connectivity and open jobs
- **Student Skills**: Verify students have skills assigned
- **Job Descriptions**: Better descriptions = better matches

---

## 🚀 Performance Tips

1. **Retrain model** when you add >5 new jobs
2. **Cache results** for 24 hours if high traffic
3. **Monitor API latency** (should be <100ms)
4. **Check database indices** for slow queries

---

## 📞 Quick Support

| Issue | Quick Fix |
|-------|-----------|
| API won't start | Port 5000 in use? Try: `netstat -ano \| findstr 5000` |
| DB connection fails | Check `.env` file credentials |
| No results returned | Train model: `python train_model.py` |
| Slow performance | Model too large? Reduce max_features in sklearn |
| Students see fallback | Check Flask logs, verify API running |

---

## 📚 Full Documentation

See: `analytics/NLP_SETUP_GUIDE.md` for complete details

---

## 🎯 Expected Behavior

1. **Student loads dashboard**
   - ✅ "Recommended for You" section appears
   - ✅ JavaScript fetches from `/student/matchedJobs`
   - ✅ PHP calls Flask API with Bearer token

2. **Flask processes request**
   - ✅ Validates token
   - ✅ Gets student skills from DB
   - ✅ Vectorizes all open jobs
   - ✅ Calculates match scores
   - ✅ Returns top 15 matches

3. **Dashboard displays results**
   - ✅ Matched jobs show with title, salary, company
   - ✅ Match percentage visible (0-100%)
   - ✅ Color-coded bar shows quality
   - ✅ Matched skills shown in green
   - ✅ Missing skills shown in gray

---

**Status: ✅ READY FOR PRODUCTION**

All components tested and verified. System is fully operational!
