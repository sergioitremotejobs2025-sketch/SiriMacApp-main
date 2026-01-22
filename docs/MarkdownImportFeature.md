# Markdown Import/Export Feature

## Overview

The Markdown Import/Export feature provides users with the ability to import tasks and subtasks from markdown files and export their current tasks to markdown format. This feature enhances the app's interoperability and allows users to work with their tasks in external tools or share them with others.

## Features

### Import Functionality
- **File Selection**: Choose markdown files from the file system
- **Format Validation**: Automatic validation of markdown syntax
- **Preview Import**: See what will be imported before confirming
- **Batch Import**: Import multiple tasks and subtasks at once
- **Completion Status**: Preserves task completion status from markdown

### Export Functionality
- **Flexible Export Options**: Choose what to include in exports
- **Customizable Formatting**: Control export appearance and organization
- **Statistics Display**: Show current task counts and completion rates
- **Preview Export**: See exactly what will be exported
- **File Save Dialog**: Choose where to save exported files

### Supported Markdown Format

The feature supports the following markdown syntax:

```markdown
# [ ] Task Title                    # Level 1 heading = Main task
## [ ] Subtask Title               # Level 2+ heading = Subtask
### [ ] Sub-subtask Title          # Level 3+ heading = Nested subtask
```

**Checkbox States:**
- `[ ]` - Incomplete task/subtask
- `[x]` - Completed task/subtask

**Examples:**
```markdown
# [ ] Project Planning
## [ ] Research requirements
## [x] Create timeline
### [ ] Define milestones
### [x] Set budget

# [ ] Development
## [ ] Setup environment
## [ ] Write code
```

## User Interface

### Main Task View Integration
- **Import Button**: Located in the task creation section
- **Export Button**: Located in the task creation section
- **Quick Access**: One-click access to import/export functionality

### Import Sheet
- **File Selection**: Choose markdown files to import
- **Format Guide**: Display supported markdown syntax
- **Validation Feedback**: Show parsing errors and warnings
- **Import Preview**: Review tasks before importing
- **Progress Indicators**: Show import status and results

### Export Sheet
- **Export Options**: Toggle switches for customization
- **Task Statistics**: Display current task counts
- **Export Preview**: Show what will be exported
- **File Save**: Choose export location and filename

### Dedicated Tab
- **Import/Export Tab**: Full-featured interface in main navigation
- **Comprehensive View**: All import/export features in one place
- **Advanced Options**: Extended functionality for power users

## Technical Implementation

### Architecture
- **MarkdownImporter**: Core parsing and import logic
- **MarkdownImportView**: Main import interface
- **MarkdownExportView**: Dedicated export interface
- **ImportPreviewView**: Preview modal for imports
- **ExportOptionsView**: Options configuration modal

### Data Flow
1. **File Selection**: User selects markdown file
2. **Content Reading**: File content is read and parsed
3. **Validation**: Content is validated for syntax errors
4. **Parsing**: Tasks and subtasks are extracted
5. **Preview**: User reviews what will be imported
6. **Import**: Tasks are created in the app
7. **Feedback**: Success/error messages are displayed

### Error Handling
- **File Read Errors**: Handle file access issues
- **Parsing Errors**: Validate markdown syntax
- **Import Errors**: Handle task creation failures
- **User Feedback**: Clear error messages and recovery suggestions

## Usage Instructions

### Importing Tasks

1. **Open Import Interface**
   - Click "Import from Markdown" button in Tasks view, or
   - Navigate to "Import/Export" tab

2. **Select File**
   - Click "Choose File" button
   - Navigate to your markdown file
   - Select the file and click "Open"

3. **Review Import**
   - Preview what will be imported
   - Check task and subtask counts
   - Verify completion statuses

4. **Confirm Import**
   - Click "Import" button
   - Wait for import to complete
   - Review success message

### Exporting Tasks

1. **Open Export Interface**
   - Click "Export to Markdown" button in Tasks view, or
   - Navigate to "Import/Export" tab

2. **Configure Options**
   - Choose what to include (completed tasks, subtasks)
   - Select sorting preferences
   - Review export preview

3. **Export File**
   - Click "Export to Markdown" button
   - Choose save location
   - Enter filename
   - Click "Save"

## File Format Specifications

### Supported File Types
- `.md` - Markdown files
- `.txt` - Plain text files
- UTF-8 encoding required

### Markdown Syntax Rules
- **Task Headings**: Must start with `#` (level 1)
- **Subtask Headings**: Must start with `##` or deeper (level 2+)
- **Checkboxes**: Must be `[ ]` or `[x]` format
- **Title Content**: Must follow checkbox with non-empty text
- **Whitespace**: Flexible spacing around elements

### Validation Rules
- **Required Elements**: Heading level, checkbox, title
- **Checkbox Format**: Exactly `[ ]` or `[x]`
- **Title Length**: Non-empty, meaningful content
- **Hierarchy**: Subtasks must have parent tasks
- **Syntax**: Valid markdown heading format

## Error Handling

### Common Import Errors
- **Invalid File Format**: File is not readable markdown
- **Syntax Errors**: Malformed checkbox or heading syntax
- **Empty Titles**: Tasks without meaningful names
- **Invalid Hierarchy**: Subtasks without parent tasks

### Error Recovery
- **Detailed Messages**: Clear explanation of what went wrong
- **Line Numbers**: Specific location of errors
- **Suggestions**: How to fix common issues
- **Partial Import**: Import valid tasks when possible

### User Guidance
- **Format Examples**: Show correct syntax
- **Best Practices**: Tips for creating importable files
- **Troubleshooting**: Common solutions to errors

## Performance Considerations

### Import Performance
- **File Size Limits**: Recommended under 1MB for optimal performance
- **Task Count Limits**: No hard limit, but large imports may take time
- **Progress Indicators**: Show import progress for large files
- **Background Processing**: Import doesn't block UI

### Export Performance
- **Real-time Preview**: Export preview updates as options change
- **Efficient Rendering**: Optimized display of large task lists
- **Memory Management**: Handle large task collections efficiently

## Accessibility Features

### Screen Reader Support
- **Descriptive Labels**: Clear button and field descriptions
- **Status Announcements**: Import/export progress updates
- **Error Reporting**: Accessible error messages
- **Navigation**: Logical tab order and focus management

### Keyboard Navigation
- **Tab Order**: Logical progression through interface
- **Shortcuts**: Keyboard shortcuts for common actions
- **Focus Indicators**: Clear visual focus indicators
- **Escape Keys**: Cancel operations with keyboard

### Visual Accessibility
- **High Contrast**: Support for high contrast modes
- **Large Text**: Scalable text sizes
- **Color Independence**: Information not conveyed by color alone
- **Clear Icons**: Meaningful and recognizable icons

## Testing

### Test Coverage
- **Unit Tests**: Core parsing and validation logic
- **UI Tests**: User interface functionality
- **Integration Tests**: End-to-end import/export workflows
- **Error Tests**: Error handling and edge cases

### Test Scenarios
- **Valid Imports**: Various markdown formats and structures
- **Invalid Imports**: Malformed files and error conditions
- **Large Files**: Performance with many tasks
- **Edge Cases**: Empty files, special characters, etc.

### Test Data
- **Sample Files**: Various markdown formats for testing
- **Error Cases**: Files designed to trigger specific errors
- **Performance Tests**: Large files for performance validation

## Future Enhancements

### Planned Features
- **Batch Import**: Import multiple files at once
- **Template Support**: Pre-built markdown templates
- **Format Conversion**: Support for other task formats
- **Cloud Integration**: Import from cloud storage services

### Potential Improvements
- **Drag and Drop**: File drag and drop support
- **Auto-sync**: Automatic import/export synchronization
- **Version Control**: Track changes in imported files
- **Collaboration**: Share task lists with team members

## Troubleshooting

### Common Issues

**Import Fails with "Invalid Format" Error**
- Check that file has `.md` or `.txt` extension
- Verify markdown syntax follows supported format
- Ensure file is saved with UTF-8 encoding

**Tasks Import but Subtasks Don't**
- Verify subtask headings use `##` or deeper levels
- Check that parent tasks are imported first
- Ensure proper hierarchy in markdown file

**Export File is Empty**
- Verify you have tasks in your app
- Check export options (completed tasks, subtasks)
- Ensure you have permission to save to chosen location

### Getting Help
- **Error Messages**: Read detailed error descriptions
- **Format Guide**: Review supported markdown syntax
- **Sample Files**: Use provided examples as templates
- **Documentation**: Refer to this guide for detailed information

## Conclusion

The Markdown Import/Export feature provides a powerful and flexible way to work with tasks across different tools and platforms. By supporting standard markdown syntax and providing comprehensive validation and preview capabilities, users can confidently import and export their task data while maintaining data integrity and user experience quality.

The feature is designed to be intuitive for new users while providing advanced options for power users, making it accessible to a wide range of users with different needs and technical expertise levels.
