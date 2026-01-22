# GitHub Authentication Fix for Workflow Scope

## Problem
Git push is failing with:
```
refusing to allow an OAuth App to create or update workflow 
`.github/workflows/test-cursor-mcp.yml` without `workflow` scope
```

## Root Cause
Your GitHub CLI token currently has these scopes:
- `gist`
- `read:org`
- `repo`

But it's missing the `workflow` scope required to push workflow files.

## Solutions

### Option 1: Interactive Authentication (Recommended)
**Already started!** Complete these steps:

1. Open this URL in your browser: https://github.com/login/device
2. Enter code: `37A8-19DD` (or the latest code shown)
3. Authorize the workflow scope

After authorization, run:
```bash
git push origin cursor/add-second-column-to-tasks-tab-8df1
```

### Option 2: Complete Authentication Manually
Run this command and follow the prompts:
```bash
gh auth refresh -h github.com -s workflow
```

### Option 3: Push Without Workflow File (Temporary Workaround)
If you want to push everything except the workflow file first:

```bash
# Remove workflow file from staging temporarily
git reset HEAD .github/workflows/test-cursor-mcp.yml

# Commit everything else
git commit -m "Add Cursor MCP testing automation (without workflow)"

# Push
git push origin cursor/add-second-column-to-tasks-tab-8df1

# Then add workflow file separately after fixing auth
git add .github/workflows/test-cursor-mcp.yml
git commit -m "Add GitHub Actions workflow for Cursor MCP tests"
git push origin cursor/add-second-column-to-tasks-tab-8df1
```

### Option 4: Use Personal Access Token
1. Go to: https://github.com/settings/tokens
2. Click "Generate new token" → "Generate new token (classic)"
3. Name it: "Workflow Access Token"
4. Select scopes:
   - ✅ `repo` (full control)
   - ✅ `workflow` (Update GitHub Action workflows)
5. Generate and copy the token
6. Use it for authentication:
```bash
git remote set-url origin https://YOUR_TOKEN@github.com/salonabib/SiriMacApp.git
git push origin cursor/add-second-column-to-tasks-tab-8df1
```

### Option 5: Switch to SSH (Long-term Solution)
If you have SSH keys set up:

```bash
# Switch remote to SSH
git remote set-url origin git@github.com:salonabib/SiriMacApp.git

# Push
git push origin cursor/add-second-column-to-tasks-tab-8df1
```

## Verification

After fixing authentication, verify scopes:
```bash
gh auth status
```

You should see `workflow` in the token scopes list.

## Quick Status Check

Current status:
- ✅ GitHub CLI installed: `/usr/local/bin/gh`
- ✅ Authenticated to: `github.com` as `salonabib`
- ✅ Current scopes: `gist`, `read:org`, `repo`
- ❌ Missing scope: `workflow`
- ✅ Branch exists on remote: `cursor/add-second-column-to-tasks-tab-8df1`
- ✅ 4 commits ready to push

---

**Recommended**: Complete Option 1 (the interactive authentication we started) as it's the simplest and safest approach.

