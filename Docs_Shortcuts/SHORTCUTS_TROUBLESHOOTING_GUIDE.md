# 🔧 Shortcuts Troubleshooting Guide

**Date**: 2025-01-22  
**Audience**: Users and Developers  
**Purpose**: Common issues and solutions for SiriMacApp Shortcuts integration

---

## Table of Contents

1. [User Issues](#user-issues)
2. [Developer Issues](#developer-issues)
3. [Siri Recognition Issues](#siri-recognition-issues)
4. [Shortcuts App Issues](#shortcuts-app-issues)
5. [Error Messages Reference](#error-messages-reference)
6. [Performance Issues](#performance-issues)
7. [Quick Reference](#quick-reference)

---

## User Issues

### Intent Not Appearing in Shortcuts App

**Symptoms:**
- Intent doesn't show up when searching
- Intent not in library
- "No results found" when searching

**Solutions:**

1. **Verify App Installation**
   - Ensure SiriMacApp is installed
   - Check app is up to date
   - Restart Shortcuts app

2. **Check Registration**
   - Intent must be registered in Info.plist
   - App must be rebuilt after adding intents
   - May need to reinstall app

3. **Clear Shortcuts Cache**
   ```
   Quit Shortcuts app
   Delete: ~/Library/Caches/com.apple.shortcuts
   Restart Shortcuts app
   ```

4. **Rebuild Intent Database**
   - macOS needs time to index new intents
   - Wait 24 hours after app installation
   - Restart Mac to force reindex

**Prevention:**
- Always rebuild app after adding intents
- Wait for indexing after installation

---

### Parameters Not Showing or Configurable

**Symptoms:**
- Parameters don't appear
- Parameters are grayed out
- Can't edit parameter values

**Solutions:**

1. **Expand Action**
   - Click on action to expand details
   - Some parameters are collapsed by default

2. **Check Parameter Type**
   - Verify parameter type is supported
   - Some types require specific formats

3. **Verify Required vs Optional**
   - Required parameters must be set
   - Optional parameters can be empty
   - Check parameter description

4. **Update App**
   - Older app versions may not support all parameters
   - Update to latest version

---

### Error: "Intent not found"

**Symptoms:**
- Error message: "Intent not found"
- Intent exists but can't be executed

**Solutions:**

1. **Check Intent Name**
   - Verify exact intent name spelling
   - Check case sensitivity (if applicable)

2. **Verify Intent Registration**
   - Intent must be in Info.plist
   - Intent struct name must match

3. **Rebuild and Reinstall**
   - Clean build folder
   - Rebuild app
   - Reinstall app

---

### Error: "Task not found"

**Symptoms:**
- Error when trying to reference a task
- Task exists but can't be found

**Solutions:**

1. **Check Task Title**
   - Verify exact spelling
   - Title matching is case-insensitive
   - Check for extra spaces

2. **List Available Tasks**
   - Use "List Activities" intent first
   - Check exact task title
   - Use that exact title in other intents

3. **Task May Have Been Deleted**
   - Verify task still exists
   - Recreate if necessary

**Example Workflow:**
```
List Activities → Choose Task → Use in Other Intent
```

---

### Error: "Project not found"

**Symptoms:**
- Error when referencing project
- Project exists but can't be found

**Solutions:**

1. **Verify Project Name**
   - Check exact spelling
   - Case-insensitive matching
   - No extra spaces

2. **List Projects**
   - Use "List Projects" intent
   - Copy exact project name
   - Use in other intents

3. **Check Project Still Exists**
   - Verify project wasn't deleted
   - Recreate if needed

---

### Error: "Parameter cannot be empty"

**Symptoms:**
- Error on intent execution
- Required parameter missing

**Solutions:**

1. **Provide Required Parameter**
   - Check which parameter is required
   - Fill in the missing value
   - Check parameter descriptions

2. **Verify Parameter Format**
   - Check if format is correct
   - Verify text length requirements
   - Check for special characters

3. **Use Default Values**
   - Some parameters have defaults
   - Leave empty to use default
   - Check intent documentation

---

### File Attachment Errors

**Symptoms:**
- "File not found" error
- "Permission denied" error
- "File too large" error

**Solutions:**

**File Not Found:**
1. Verify file path is correct
2. Use absolute path (full path)
3. Check file exists
4. Verify file hasn't been moved

**Permission Denied:**
1. Check file permissions
2. Grant Shortcuts app file access
3. System Settings → Privacy & Security → Files and Folders
4. Enable access for Shortcuts

**File Too Large:**
1. Maximum file size: 100MB
2. Compress file if too large
3. Use cloud storage link instead

---

## Developer Issues

### Intent Not Executing

**Symptoms:**
- Intent compiles but doesn't run
- Silent failure
- No error message

**Solutions:**

1. **Check Thread Safety**
   ```swift
   // ✅ Correct
   let tasks = await TaskManager.shared.tasks
   
   // ❌ Incorrect
   let tasks = TaskManager.shared.tasks
   ```

2. **Verify Async/Await**
   - All manager access must be async
   - Use `await` for all operations
   - Check for blocking operations

3. **Error Handling**
   - Verify errors are thrown properly
   - Check error message format
   - Use `needsValueError` for validation

---

### Info.plist Registration Issues

**Symptoms:**
- Intent doesn't appear in library
- Intent shows but doesn't work
- Registration errors

**Solutions:**

1. **Verify Dictionary Structure**
   ```xml
   <dict>
       <key>NSAppIntentsName</key>
       <string>IntentStructName</string>
       <key>NSAppIntentsTitle</key>
       <string>User-Friendly Title</string>
       <key>NSAppIntentsDescription</key>
       <string>Description</string>
   </dict>
   ```

2. **Check Name Matching**
   - Struct name must match exactly
   - Case-sensitive
   - No typos

3. **Array Format**
   - Must be in `<array>` tag
   - Proper closing tags
   - Valid XML format

---

### App Shortcuts Not Working

**Symptoms:**
- Siri doesn't recognize phrases
- Phrase works but no response
- Wrong intent triggered

**Solutions:**

1. **Phrase Format**
   ```swift
   phrases: [
       "Action in ${applicationName}",
       "Alternative phrase in ${applicationName}"
   ]
   ```

2. **Natural Language**
   - Use natural, conversational phrases
   - Avoid overly technical terms
   - Test with Siri multiple times

3. **Wait for Indexing**
   - Siri needs 24 hours to index
   - Restart Mac to force reindex
   - Test after waiting period

4. **Unique Phrases**
   - Make phrases unique to your app
   - Avoid generic phrases
   - Use app name in phrases

---

## Siri Recognition Issues

### Siri Doesn't Recognize Phrase

**Symptoms:**
- Siri says "I don't understand"
- Wrong app responds
- No response at all

**Solutions:**

1. **Speak Clearly**
   - Enunciate clearly
   - Speak at normal pace
   - Reduce background noise

2. **Include App Name**
   - Always include "in SiriMacApp"
   - Or use app's actual name
   - Helps Siri identify correct app

3. **Try Alternative Phrases**
   - Intent has multiple phrases
   - Try different wordings
   - Test which works best

4. **Check Siri Settings**
   - System Settings → Siri
   - Verify Siri is enabled
   - Check language settings

5. **Wait for Indexing**
   - New phrases need 24 hours
   - Restart helps force reindex
   - Test after waiting period

---

### Wrong Intent Triggered

**Symptoms:**
- Says correct phrase but wrong action
- Different app responds
- Conflicting phrases

**Solutions:**

1. **Make Phrases More Unique**
   - Add distinguishing words
   - Include app-specific context
   - Avoid generic terms

2. **Review Phrase List**
   - Check for conflicts
   - Ensure uniqueness
   - Test all phrases

3. **Test Thoroughly**
   - Test each phrase individually
   - Verify correct intent triggers
   - Document working phrases

---

## Shortcuts App Issues

### Shortcut Runs But No Output

**Symptoms:**
- Shortcut executes
- No error message
- No visible result

**Solutions:**

1. **Add Show Action**
   - Add "Show Notification" action
   - Add "Show Result" action
   - Display return values

2. **Check Return Values**
   - Verify intent returns a value
   - Check return value format
   - Test with simple display

3. **Workflow Debugging**
   - Add intermediate notifications
   - Test each step separately
   - Verify data flow

---

### Shortcut Runs Slowly

**Symptoms:**
- Intent takes long time
- Shortcut hangs
- Performance issues

**Solutions:**

1. **Check Manager Operations**
   - Verify async operations
   - Check for blocking calls
   - Profile performance

2. **Reduce Data Size**
   - Limit list sizes
   - Filter early
   - Use pagination

3. **Optimize Workflow**
   - Reduce action count
   - Combine operations
   - Cache results

---

## Error Messages Reference

### Common Error Messages

**"Activity title cannot be empty"**
- **Cause**: Empty task title provided
- **Solution**: Provide a non-empty title
- **Recovery**: Check input parameter

**"Task 'X' not found"**
- **Cause**: Task doesn't exist or wrong spelling
- **Solution**: List tasks to see available options
- **Recovery**: Use "List Activities" first

**"Project 'X' not found"**
- **Cause**: Project doesn't exist or wrong spelling
- **Solution**: List projects to see available options
- **Recovery**: Use "List Projects" first

**"A project with this name already exists"**
- **Cause**: Duplicate project name
- **Solution**: Use different name or add to existing
- **Recovery**: Check existing projects

**"File not found at path: X"**
- **Cause**: File path incorrect or file moved
- **Solution**: Verify file path and existence
- **Recovery**: Check file location and permissions

**"Search query must be at least 2 characters"**
- **Cause**: Search term too short
- **Solution**: Provide at least 2 characters
- **Recovery**: Enter longer search query

**"Parameter must be X characters or less"**
- **Cause**: Input exceeds maximum length
- **Solution**: Shorten input to within limit
- **Recovery**: Check character count

---

## Performance Issues

### Intent Execution Slow

**Symptoms:**
- Intent takes > 1 second
- Timeout errors
- Poor responsiveness

**Solutions:**

1. **Profile Execution**
   - Measure execution time
   - Identify bottlenecks
   - Optimize slow operations

2. **Check Data Size**
   - Large datasets slow operations
   - Consider pagination
   - Filter data early

3. **Network Operations**
   - AI features use network
   - Check connection speed
   - Handle timeouts gracefully

---

## Quick Reference

### Common Fixes Checklist

**Intent Not Appearing:**
- [ ] App installed and up to date
- [ ] Shortcuts app restarted
- [ ] Waited 24 hours for indexing
- [ ] Mac restarted
- [ ] Cache cleared

**Siri Not Working:**
- [ ] Siri enabled in settings
- [ ] Included app name in phrase
- [ ] Waited 24 hours after installation
- [ ] Tried alternative phrases
- [ ] Restarted Siri

**Error Messages:**
- [ ] Read error message carefully
- [ ] Check parameter values
- [ ] Verify data exists (tasks/projects)
- [ ] Check file paths and permissions
- [ ] Review error recovery suggestions

**Parameters:**
- [ ] Expanded action to see all parameters
- [ ] Provided required parameters
- [ ] Checked parameter format
- [ ] Verified parameter length limits

---

## Getting Help

### Documentation

- **API Documentation**: `INTENT_API_DOCUMENTATION.md`
- **User Guide**: `USER_SHORTCUTS_INTEGRATION_GUIDE.md`
- **Examples**: `SHORTCUT_EXAMPLES.md`

### Debugging Steps

1. **Reproduce Issue**
   - Document exact steps
   - Note error messages
   - Capture screenshots

2. **Check Logs**
   - Console app logs
   - Shortcuts app logs
   - System logs

3. **Test Components**
   - Test intent in isolation
   - Test with minimal parameters
   - Test related intents

4. **Compare Working**
   - Compare with working intent
   - Check differences
   - Apply fixes

---

## Prevention Tips

### For Users

1. **Keep App Updated**
   - Install latest versions
   - Check for updates regularly

2. **Use Correct Parameters**
   - Read parameter descriptions
   - Verify input format
   - Check required fields

3. **List Before Use**
   - List tasks/projects first
   - Use exact names
   - Verify data exists

### For Developers

1. **Test Thoroughly**
   - Test all error scenarios
   - Verify parameter validation
   - Check error messages

2. **Follow Patterns**
   - Use established patterns
   - Consistent error handling
   - Proper async/await

3. **Document Changes**
   - Update documentation
   - Note breaking changes
   - Provide migration guides

---

**Last Updated**: 2025-01-22  
**Version**: 1.0

