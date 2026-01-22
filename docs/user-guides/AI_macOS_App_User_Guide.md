# 🤖 AI macOS App - User Guide
**Version 1.2.0**

## Recent Updates

### Task 4.3: User Preferences (TDD)
- Comprehensive TDD test suite for user preferences implemented.
- All 40 tests passing (100%).
- Coverage includes: model, persistence, migration, validation, mock system, refactoring, integration, and documentation.
- See `Tests/SiriMacAppTests/UserPreferencesTests.swift` for details.

**Next step:** UI implementation for user preferences (settings screen, controls, and integration with preferences manager).

---

## Table of Contents
1. [Getting Started](#getting-started)
2. [Task Management](#task-management)
3. [AI Assistant](#ai-assistant)
4. [ChatGPT Integration](#chatgpt-integration)
5. [Text Summarization](#text-summarization)
6. [Notes Management](#notes-management)
7. [Weather Integration](#weather-integration)
8. [Projects & Organization](#projects--organization)
9. [Settings & Configuration](#settings--configuration)
10. [Advanced Features](#advanced-features)
11. [Troubleshooting](#troubleshooting)

---

## Getting Started

### System Requirements
- **macOS 14.0 or later**
- **4GB RAM minimum**
- **100MB available storage**
- **Internet connection** (for ChatGPT and Weather features)

### Installation & Setup

1. **Launch the Application**
   - Double-click the application icon
   - The main window will open with a tab-based interface

2. **First-Time Setup**
   - The app will automatically create necessary data folders
   - No additional configuration required for basic features
   - For ChatGPT features, you'll need to add an API key (optional)

3. **Main Interface Overview**
   The application features a tabbed interface with the following sections:
   - **Tasks**: Task management and creation
   - **Projects**: Project organization
   - **AI Assistant**: AI-powered text analysis
   - **ChatGPT**: Direct chat with AI
   - **Text Analysis**: Advanced text summarization
   - **Notes**: Note creation and management
   - **Weather**: Current weather information
   - **Settings**: App configuration

---

## Task Management

### Creating Tasks

1. **Navigate to the Tasks Tab**
   - Click on the "Tasks" tab in the main interface

2. **Add a New Task**
   - Click the "Add Task" button (+ icon)
   - Enter task title and description
   - Set priority level (Low, Medium, High)
   - Add due date (optional)
   - Click "Save" to create the task

3. **Task Properties**
   - **Title**: Brief description of the task
   - **Description**: Detailed information
   - **Priority**: Visual indicators with colors
     - 🟢 Low Priority (Green)
     - 🟡 Medium Priority (Yellow)
     - 🔴 High Priority (Red)
   - **Due Date**: Optional deadline
   - **Status**: Not Started, In Progress, Completed

### Managing Tasks

1. **Edit Tasks**
   - Click on any task to open the edit view
   - Modify any task properties
   - Save changes

2. **Complete Tasks**
   - Check the completion box next to a task
   - Completed tasks will move to the "Completed" section

3. **Delete Tasks**
   - Click the trash icon next to a task
   - Confirm deletion when prompted

4. **Task Organization**
   - Tasks are automatically sorted by priority and due date
   - Use the filter options to view specific task types

### Subtasks

1. **Creating Subtasks**
   - Open a task's detail view
   - Click "Add Subtask"
   - Enter subtask details
   - Subtasks inherit the parent task's project

2. **Managing Subtasks**
   - **Drag & Drop**: Reorder subtasks by dragging
   - **Complete**: Check off individual subtasks
   - **Edit**: Click on subtask to modify
   - **Delete**: Remove unwanted subtasks

3. **Subtask Progress**
   - Parent task shows completion percentage
   - Visual progress bar indicates overall completion

### File Attachments

1. **Attaching Files**
   - Open task details
   - Click "Attach File" button
   - Select file from your system
   - File size and type are automatically tracked

2. **Managing Attachments**
   - View attached files in the task detail view
   - Download files by clicking the download button
   - Remove attachments if no longer needed

3. **Supported File Types**
   - Documents (PDF, DOC, TXT)
   - Images (PNG, JPG, GIF)
   - Archives (ZIP, RAR)
   - And many more

---

## AI Assistant

### Overview
The AI Assistant provides intelligent text analysis and task-related suggestions using advanced algorithms.

### Text Summarization

1. **Access the Feature**
   - Navigate to the "AI Assistant" tab
   - Select "Text Summarization"

2. **Input Text**
   - Paste or type text in the input field
   - Text can be articles, emails, documents, or any content

3. **Choose Summarization Method**
   - **Extractive**: Selects key sentences from original text
   - **Abstractive**: Generates new summary text
   - **Hybrid**: Combines both methods for optimal results

4. **Generate Summary**
   - Click "Summarize" button
   - AI will process the text and provide a concise summary
   - Summary length adapts to input text size

<!-- Sentiment Analysis section removed -->

### Task Suggestions

1. **AI-Powered Task Creation**
   - Input a project description or goal
   - Click "Generate Task Suggestions"
   - AI will suggest:
     - Individual tasks to complete the goal
     - Appropriate priority levels
     - Estimated time requirements
     - Task dependencies

2. **Smart Task Categorization**
   - Existing tasks can be auto-categorized
   - AI suggests project assignments
   - Recommends task groupings

### Smart Reminders

1. **Automatic Reminder Suggestions**
   - When creating tasks, AI analyzes content
   - Suggests optimal reminder times
   - Considers task priority and typical workflows
   - Can be accepted, modified, or ignored

---

## ChatGPT Integration

### Setup

1. **API Key Configuration**
   - Navigate to Settings → ChatGPT
   - Enter your OpenAI API key
   - Key is securely stored locally
   - Test connection to verify setup

2. **Getting an API Key**
   - Visit openai.com
   - Create an account or sign in
   - Navigate to API section
   - Generate a new API key
   - Copy and paste into the app

### Using ChatGPT

1. **Starting a Conversation**
   - Go to the "ChatGPT" tab
   - Type your message in the input field
   - Press Enter or click "Send"
   - AI will respond in real-time

2. **Conversation Features**
   - **Context Awareness**: AI remembers conversation history
   - **Follow-up Questions**: Ask for clarification or details
   - **Multi-turn Conversations**: Extended discussions

3. **Chat Controls**
   - **New Conversation**: Start fresh conversation
   - **Clear History**: Remove conversation history
   - **Export Chat**: Save conversation to file

### Task Creation from Chat

1. **Extract Tasks from Conversations**
   - During chat, identify actionable items
   - Click "Create Task from Message"
   - AI will suggest task details:
     - Title extracted from message
     - Priority based on urgency
     - Due date if mentioned
     - Category assignment

2. **Bulk Task Creation**
   - Describe a project in chat
   - Ask AI to break it into tasks
   - Select multiple items to create as tasks
   - All tasks automatically organized

### Note Creation from Chat

1. **Convert Conversations to Notes**
   - Select important chat messages
   - Click "Create Note from Chat"
   - AI summarizes key points
   - Note is saved with timestamp and context

2. **Meeting Notes**
   - Use ChatGPT during meetings
   - Ask for meeting summaries
   - Convert to structured notes
   - Include action items and decisions

---

## Text Summarization

### Advanced Text Analysis

1. **Multiple Summarization Methods**
   
   **Extractive Summarization**
   - Selects most important sentences
   - Preserves original wording
   - Best for factual content
   - Process:
     - Sentence scoring based on keywords
     - Length and position analysis
     - Entity recognition
     - Top sentences selected

   **Abstractive Summarization**
   - Generates new text
   - Paraphrases key concepts
   - More natural language
   - Process:
     - Key concept extraction
     - Template-based generation
     - Entity relationship mapping
     - Coherent summary creation

   **Hybrid Summarization**
   - Combines both methods
   - Optimal for most content types
   - Balances accuracy and readability

2. **Input Options**
   - **Direct Text**: Copy-paste content
   - **File Upload**: PDF, DOC, TXT files
   - **URL Import**: Summarize web articles
   - **Note Integration**: Summarize existing notes

3. **Customization**
   - **Summary Length**: Short, Medium, Long
   - **Focus Areas**: Key topics to emphasize
   - **Output Format**: Paragraph or bullet points
   - **Language Style**: Technical, casual, formal

### Evaluation Metrics

1. **Quality Assessment**
   - **ROUGE Score**: Measures text overlap
   - **BLEU Score**: Translation quality assessment
   - **BERT Score**: Semantic similarity
   - **Readability**: Grade level and clarity

2. **Performance Tracking**
   - Processing time for different text lengths
   - Method comparison results
   - User satisfaction ratings
   - Accuracy improvements over time

---

## Notes Management

### Creating Notes

1. **New Note Creation**
   - Navigate to "Notes" tab
   - Click "New Note" button
   - Enter title and content
   - Add tags for organization
   - Save when complete

2. **Note Properties**
   - **Title**: Descriptive note name
   - **Content**: Rich text support
   - **Tags**: Organizational labels
   - **Created Date**: Automatic timestamp
   - **Last Modified**: Update tracking

### Note Organization

1. **Tagging System**
   - Add multiple tags per note
   - Filter notes by tags
   - Create tag hierarchies
   - Auto-suggestion for existing tags

2. **Search Functionality**
   - Full-text search across all notes
   - Search by title, content, or tags
   - Advanced filters by date range
   - Saved search queries

### AI-Enhanced Notes

1. **Automatic Summarization**
   - Long notes can be auto-summarized
   - Extract key points and highlights
   - Generate executive summaries
   - Create abstract versions

2. **Task Creation from Notes**
   - Identify actionable items in notes
   - Convert bullet points to tasks
   - Assign priorities based on content
   - Link tasks back to source notes

3. **Smart Suggestions**
   - Related note recommendations
   - Tag suggestions based on content
   - Link discovery between notes
   - Content enhancement suggestions

---

## Weather Integration

### Current Weather Display

1. **Location-Based Weather**
   - Automatic location detection
   - Current temperature and conditions
   - Weather icons and descriptions
   - Feels-like temperature

2. **Weather Details**
   - Humidity levels
   - Wind speed and direction
   - Visibility conditions
   - Atmospheric pressure

### Weather-Aware Features

1. **Task Scheduling**
   - Outdoor tasks consider weather
   - Rainy day activity suggestions
   - Weather-appropriate reminders

2. **Daily Planning**
   - Weather influences task priorities
   - Outdoor vs indoor task recommendations
   - Seasonal activity suggestions

---

## Projects & Organization

### Project Creation

1. **New Project Setup**
   - Navigate to "Projects" tab
   - Click "New Project"
   - Enter project details:
     - Name and description
     - Start and end dates
     - Project category
     - Team members (if applicable)

2. **Project Structure**
   - **Phases**: Break projects into phases
   - **Milestones**: Key achievement points
   - **Dependencies**: Task relationships
   - **Resources**: File attachments and links

### Task Organization

1. **Project Assignment**
   - Assign tasks to specific projects
   - Organize by project phases
   - Track project completion percentage
   - View project-specific task lists

2. **Project Dashboard**
   - Overall project statistics
   - Task completion rates
   - Timeline visualization
   - Resource utilization

### Archive System

1. **Project Archiving**
   - Archive completed projects
   - Maintain historical records
   - Restore archived projects if needed
   - Export project data

2. **Data Retention**
   - Archived projects remain searchable
   - Historical reporting capabilities
   - Learning from past projects
   - Template creation from archives

---

## Settings & Configuration

### General Settings

1. **Display Preferences**
   - Theme selection (Light/Dark)
   - Font size and family
   - Color scheme customization
   - Layout density options

2. **Notification Settings**
   - Task reminder notifications
   - Due date alerts
   - Project milestone notifications
   - Chat message alerts

3. **Data Management**
   - Backup and restore options
   - Data export capabilities
   - Storage location settings
   - Cleanup and maintenance

### API Configuration

1. **OpenAI Settings**
   - API key management
   - Model selection (GPT-3.5, GPT-4)
   - Usage tracking and limits
   - Error handling preferences

2. **Weather Settings**
   - Location preferences
   - Unit system (Metric/Imperial)
   - Update frequency
   - Privacy settings

### Accessibility

1. **VoiceOver Support**
   - Full screen reader compatibility
   - Keyboard navigation
   - High contrast options
   - Text scaling

2. **Siri Integration**
   - Voice command setup
   - Shortcut creation
   - App intent configuration
   - Privacy preferences

---

## Advanced Features

### Siri Shortcuts

1. **Quick Task Creation**
   - "Hey Siri, add a task"
   - Voice-to-text input
   - Priority detection from speech
   - Automatic categorization

2. **Status Updates**
   - "Hey Siri, what are my tasks today?"
   - Project status inquiries
   - Deadline reminders
   - Completion confirmations

### App Intents Integration

1. **System Integration**
   - Spotlight search for tasks
   - Quick actions from dock
   - Menu bar integration
   - Global hotkey support

2. **Automation Support**
   - Shortcuts app integration
   - Automator compatibility
   - AppleScript support
   - Terminal commands

### Performance Optimization

1. **Text Processing**
   - Efficient algorithms for large texts
   - Background processing
   - Memory management
   - Caching strategies

2. **Data Sync**
   - Local data storage
   - Backup mechanisms
   - Version control
   - Conflict resolution

---

## Troubleshooting

### Common Issues

1. **Application Won't Start**
   - Check system requirements
   - Verify file permissions
   - Restart application
   - Check available disk space

2. **ChatGPT Not Working**
   - Verify API key is correct
   - Check internet connection
   - Confirm OpenAI service status
   - Review usage limits

3. **Tasks Not Saving**
   - Check available storage
   - Verify write permissions
   - Restart application
   - Check for data corruption

### Performance Issues

1. **Slow Text Processing**
   - Reduce text input size
   - Close other applications
   - Check available memory
   - Update to latest version

2. **UI Responsiveness**
   - Reduce visual effects
   - Close unused tabs
   - Restart application
   - Check system resources

### Data Recovery

1. **Backup Restoration**
   - Locate backup files
   - Use built-in restore function
   - Manual file recovery
   - Contact support if needed

2. **Lost API Keys**
   - Re-enter API keys in settings
   - Verify key validity
   - Check OpenAI account status
   - Generate new keys if needed

### Getting Help

1. **Built-in Help**
   - In-app help documentation
   - Feature tutorials
   - Video guides
   - FAQ section

2. **Support Resources**
   - GitHub issues page
   - Community forums
   - Email support
   - Feature requests

---

## Tips for Success

### Best Practices

1. **Task Management**
   - Use clear, descriptive titles
   - Set realistic due dates
   - Break large tasks into subtasks
   - Regular task review and cleanup

2. **AI Features**
   - Provide context for better results
   - Experiment with different methods
   - Review and refine AI suggestions
   - Use feedback to improve accuracy

3. **Organization**
   - Consistent project naming
   - Regular archiving of completed work
   - Use tags effectively
   - Maintain clean data structure

### Productivity Tips

1. **Daily Workflow**
   - Start day by reviewing tasks
   - Use AI for task prioritization
   - Check weather for outdoor tasks
   - End day with progress review

2. **Project Management**
   - Use ChatGPT for project planning
   - Regular milestone reviews
   - Utilize subtasks for complex projects
   - Archive completed projects promptly

3. **Note-Taking**
   - Use AI summarization for long content
   - Create tasks from meeting notes
   - Tag notes consistently
   - Regular note organization

---

**Congratulations!** You're now ready to make the most of the AI macOS App. This powerful tool combines traditional task management with cutting-edge AI capabilities to enhance your productivity and organization.

For additional support or feature requests, please visit our GitHub repository or contact our support team.

**Happy organizing!** 🚀

## Animation System Theming and Customization (3.0.4)

You can now customize the look and feel of UI animations:

- **Choose a theme:** Go to Settings > Animation Theme. Select from Gentle, Expressive, or Minimal.
- **Theme details:** Each theme offers different animation curves, durations, and accessibility compatibility.
- **Persistence:** Your selection is saved and will be used throughout the app.
- **Accessibility:** Themes are compatible with reduced motion and high contrast settings.

Developers can register new themes via the `AnimationThemeManager` API.

## Animation Analytics and Personalization (3.0.5)

The app now provides analytics and personalization features:

- **Analytics Dashboard:** Go to Settings > Analytics Dashboard to view usage statistics, theme usage charts, and performance metrics.
- **Privacy Controls:** Control what data is collected and how long it's retained. All analytics are anonymous and local.
- **Personalization:** Receive intelligent recommendations for themes and settings based on your usage patterns.
- **Performance Insights:** Get suggestions for performance optimization based on your system's capabilities.

All analytics respect your privacy settings and can be disabled at any time.