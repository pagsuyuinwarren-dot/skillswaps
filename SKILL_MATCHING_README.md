# Skill Matching System - Documentation

## Overview

The Pagsuyuin platform now includes an intelligent **AI-powered skill matching system** that recommends jobs to students based on their current portfolio skills. This system is **dynamic** and **real-time**, meaning it always reflects the student's latest skills.

## How It Works

### 1. **Real-Time Skill Extraction**
- When a student visits their dashboard, the system queries their current skills from the `student_skills` table
- This ensures that any changes they made to their portfolio are immediately reflected
- **Result**: If a student adds a new skill to their portfolio, those recommendations update instantly

### 2. **Dynamic Job Matching**
The matching algorithm:
1. **Extracts** the student's current skills from their portfolio
2. **Retrieves** all open job posts with their required skills
3. **Calculates** skill overlap:
   - `matched_skills` = intersection of student skills and job requirements
   - `missing_skills` = job requirements not in student portfolio
   - `match_percentage` = (matched / total_required) × 100
4. **Ranks** jobs by match percentage (highest first)
5. **Returns** top 15 recommendations with detailed scoring

### 3. **Visual Indicators**
Each recommended job displays:
- **Match Score**: 0-100% color-coded
  - 🟢 **90%+** = Excellent (Green)
  - 🟡 **70-89%** = Good (Orange-Yellow)
  - 🟠 **50-69%** = Fair (Orange)
  - 🔴 **<50%** = Poor (Red)
- **Match Bar**: Visual progress bar showing skill alignment
- **Your Skills**: Green badges showing matched skills
- **Learn These**: Gray badges showing missing skills

### 4. **Refresh Functionality**
- **Refresh Button**: "🔄 Refresh Recommendations" 
- Located above the matched jobs section
- Manually triggers a fresh calculation
- Useful after updating portfolio skills
- Shows loading animation during refresh

## Architecture

### Components

#### **Backend Services**
```
app/Services/SkillMatcherService.php
├── getMatchedJobs()          → Tries NLP API first, falls back to dynamic
├── getMatchedJobsDynamic()   → Main algorithm (always current)
├── getStudentSkills()        → Gets current portfolio skills
└── getGenericJobList()       → Fallback for students with no skills
```

#### **Controller**
```
app/Controllers/StudentController.php
└── matchedJobs()             → API endpoint that returns JSON recommendations
```

#### **Views**
```
app/Views/student_dashboard.php
├── Recommended for You section
├── Refresh button
└── JavaScript for fetching and rendering
```

#### **Database Queries**
```sql
-- Get student's current skills
SELECT DISTINCT s.skill_name
FROM student_skills ss
JOIN skills s ON ss.skill_id = s.skill_id
WHERE ss.student_id = ?

-- Get open jobs with requirements
SELECT jp.job_id, jp.title, jp.description, jp.salary, ... 
       GROUP_CONCAT(DISTINCT s.skill_name) as required_skills
FROM job_post jp
LEFT JOIN job_skill_requirement jsr ON jp.job_id = jsr.job_id
LEFT JOIN skills s ON jsr.skill_id = s.skill_id
WHERE jp.status = 'open'
```

## Key Features

### ✅ **Always Current**
- Queries student skills on **every request**
- No caching delays
- Changes take effect immediately

### ✅ **Fallback Mechanisms**
1. **Primary**: NLP/ML API (if available)
2. **Secondary**: Dynamic database-driven matching
3. **Tertiary**: Generic job list (if no skills)

### ✅ **Performance Optimized**
- Limits query to 50 jobs, returns top 15
- Database indexes on `job_post`, `student_skills`
- Fast MySQL JOIN operations

### ✅ **User-Friendly**
- Color-coded match scores
- Shows both matched AND missing skills
- One-click refresh button
- Loading animations

## API Endpoint

### `GET /student/matchedJobs`
Returns JSON with recommended jobs

**Response:**
```json
{
  "success": true,
  "student_id": 123,
  "matched_jobs": [
    {
      "job_id": 456,
      "title": "PHP Developer",
      "description": "Build web applications...",
      "salary": 50000,
      "company_name": "Tech Corp",
      "match_score": 0.85,
      "match_percentage": 85,
      "student_skills_matched": ["php", "mysql", "javascript"],
      "missing_skills": ["docker", "kubernetes"],
      "total_required_skills": 5
    }
  ],
  "count": 15
}
```

## Database Schema Requirements

### Required Tables

1. **student_skills**
   - `student_id` (INT)
   - `skill_id` (INT)
   - Foreign keys to `student_profiles` and `skills`

2. **job_skill_requirement**
   - `job_id` (INT)
   - `skill_id` (INT)
   - Foreign keys to `job_post` and `skills`

3. **skills**
   - `skill_id` (INT, Primary)
   - `skill_name` (VARCHAR)

4. **job_post**
   - `job_id` (INT, Primary)
   - `title` (VARCHAR)
   - `description` (TEXT)
   - `salary` (DECIMAL)
   - `status` (ENUM: 'open', 'closed', etc.)

## Workflow Diagram

```
Student Dashboard
       ↓
[Load Page]
       ↓
/student/matchedJobs API Call
       ↓
StudentController::matchedJobs()
       ↓
SkillMatcherService::getMatchedJobsDynamic()
       ↓
Query: Get Student Skills [student_skills → skills]
Query: Get Jobs with Requirements [job_post → job_skill_requirement → skills]
       ↓
For Each Job:
  - Calculate matched_skills (intersection)
  - Calculate missing_skills (difference)
  - Calculate match_percentage
  - Sort by percentage DESC
       ↓
Return Top 15 Jobs as JSON
       ↓
JavaScript Renders Cards with:
  - Color-coded match score
  - Skill badges (matched/missing)
  - Job details (title, salary, etc.)
```

## Usage Example

### For Students
1. Update portfolio skills → Skills table is updated
2. Visit student dashboard → "Recommended for You" section loads
3. See jobs matched to **current** skills
4. Click "🔄 Refresh Recommendations" → Get fresh matches
5. Click job card → View full details and apply

### For Developers

**Trigger refresh manually:**
```javascript
// In JavaScript
await fetch('/Pagsuyuin/student/matchedJobs')
  .then(r => r.json())
  .then(data => console.log(data.matched_jobs))
```

**Get skills for a student:**
```php
$skillMatcher = new SkillMatcherService();
$skills = $skillMatcher->getStudentSkills($student_id);
```

**Get dynamic matches:**
```php
$skillMatcher = new SkillMatcherService();
$matches = $skillMatcher->getMatchedJobsDynamic($student_id, 15);
```

## Configuration

### Environment Variables
Ensure these are set in `.env`:
```
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASS=password
DB_NAME=skillswapdb
NLP_API_TOKEN=change_me
```

### File Locations
- Service: `app/Services/SkillMatcherService.php`
- Controller: `app/Controllers/StudentController.php`
- View: `app/Views/student_dashboard.php`
- Styles: `public/css/student_dashboard_style.css`

## Troubleshooting

### Problem: No matched jobs showing
**Solution**: Check that student has skills in `student_skills` table
```sql
SELECT * FROM student_skills WHERE student_id = ?;
```

### Problem: Matches not updating after skill change
**Cause**: Database not updated
**Solution**: Verify changes are saved to `student_skills` table

### Problem: Wrong match scores
**Cause**: Job skills not properly linked
**Solution**: Check `job_skill_requirement` table
```sql
SELECT * FROM job_skill_requirement WHERE job_id = ?;
```

### Problem: Slow loading
**Cause**: Too many jobs or missing indexes
**Solution**: Add indexes:
```sql
ALTER TABLE job_post ADD INDEX idx_status (status);
ALTER TABLE student_skills ADD INDEX idx_student (student_id);
ALTER TABLE job_skill_requirement ADD INDEX idx_job (job_id);
```

## Future Enhancements

### Planned Features
1. **ML Model Integration**: Use Python/scikit-learn for TF-IDF similarity
2. **Model Retraining**: Periodic model updates with new jobs/skills
3. **Caching Layer**: Redis cache for high-traffic scenarios
4. **Skill Gap Analysis**: Recommend courses for missing skills
5. **Job Alerts**: Notify students when new high-match jobs appear
6. **Analytics**: Track which recommendations led to applications

### Optional: Python NLP Module
If you want advanced ML matching:
```bash
pip install scikit-learn joblib mysql-connector-python
```

The Python module (`analytics/skill_matcher.py`) provides TF-IDF-based matching using job descriptions.

## Support

For issues or questions about the skill matching system:
1. Check database schema first
2. Verify student has skills in portfolio
3. Review error logs in `error.log`
4. Check browser console for JavaScript errors

---

**Last Updated**: December 3, 2025
**System**: Pagsuyuin Platform - AI-Powered Skill Matching
