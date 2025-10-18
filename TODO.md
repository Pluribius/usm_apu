# USM APU Project - Development TODO List

## 🚨 High Priority - Core Functionality

### 1. Fix APU Activity Length Calculator
- **Status**: 🔴 Not Started
- **Description**: The current activity duration calculation needs refinement
- **Tasks**:
  - [ ] Review current length calculation algorithm
  - [ ] Implement proper duration calculation based on resource quantities
  - [ ] Add validation for minimum/maximum activity durations
  - [ ] Test with various resource combinations
  - [ ] Update UI to reflect accurate duration estimates

### 2. Enable Editing Existing Activities
- **Status**: 🔴 Not Started  
- **Description**: Users need to modify existing activities without recreating them
- **Tasks**:
  - [ ] Add edit button/gesture to activity list items
  - [ ] Modify `ActivityDetailScreen` to accept existing activity data
  - [ ] Implement update callbacks in `ActivityListFrame`
  - [ ] Ensure total costs recalculate when activities are edited
  - [ ] Test edit functionality with all activity fields

## 📊 Medium Priority - Data Visualization

### 3. Show Activities on Investment Graph
- **Status**: 🔴 Not Started
- **Description**: Visualize activity costs and timelines on investment chart
- **Tasks**:
  - [ ] Map activity data to graph data points
  - [ ] Add interactive tooltips showing activity details
  - [ ] Color-code activities by category (activity 1, activity 2)

## 💾 Medium Priority - Data Management

### 4. Add Load/Save Options for Activity List
- **Status**: 🔴 Not Started
- **Description**: Save and load complete project activity lists
- **Tasks**:
  - [ ] Implement JSON serialization for Activity models
  - [ ] Add file picker for loading saved projects
  - [ ] Create project save/load dialog interface
  - [ ] Implement local storage using shared_preferences
  - [ ] Add project metadata (name, date, description)
  - [ ] Include error handling for corrupted save files

### 5. Add PDF Export Capability
- **Status**: 🔴 Not Started
- **Description**: Export complete project as professional PDF report
- **Tasks**:
  - [ ] Implement screenshot capture for investment chart
  - [ ] Implement screenshot capture for Kanban schedule
  - [ ] Add project summary and cost analysis sections
  - [ ] Implement file sharing/saving functionality

## 🎨 Low Priority - UI/UX Improvements

### 6. Create Kanban Graph for Activities Schedule
- **Status**: 🔴 Not Started
- **Description**: Implement Kanban board for activity scheduling and tracking
- **Tasks**:
  - [ ] Design Kanban board layout (To Do, In Progress, Completed)
  - [ ] Create draggable activity cards between columns
  - [ ] Implement activity dependency tracking
  - [ ] Add timeline visualization on Kanban cards
  - [ ] Include progress indicators and status updates

### 7. Enhanced Activity List Features
- **Status**: 🔴 Not Started
- **Tasks**:
  - [ ] Add activity search/filter functionality
  - [ ] Implement activity sorting (by cost, duration, name)
  - [ ] Add activity categories/tags


### 8. Data Validation & Error Handling
- **Status**: 🔴 Not Started
- **Tasks**:
  - [ ] Add input validation for all numeric fields
  - [ ] Implement error boundaries for calculations
  - [ ] Add user-friendly error messages
  - [ ] Include data integrity checks

## 🔧 Technical Debt & Refactoring

### 9. Code Quality Improvements
- **Status**: 🔴 Not Started
- **Tasks**:
  - [ ] Add  unit tests
  - [ ] Refactor large widget methods

## 📋 Current Blockers & Dependencies

### Blockers:
1. **Activity editing** depends on proper state management implementation
2. **PDF export** requires selection of appropriate PDF generation library
3. **Graph integration** needs finalization of chart design requirements

### Dependencies:
- Flutter chart library (charts_flutter, fl_chart, etc.)
- PDF generation package (printing, pdf, pdf_render)
- File handling (file_picker, shared_preferences, path_provider)

## 🎯 Next Sprint Focus (Priority Order)

1. **Enable Editing Existing Activities** - Critical for user workflow
2. **Fix APU Activity Length Calculator** - Core functionality fix
3. **Add Load/Save Options** - Essential data persistence
4. **Investment Graph Integration** - High-value visualization
5. **Kanban Schedule Implementation** - Project management feature
6. **PDF Export** - Reporting and sharing capability

## 📝 Notes & Considerations

### User Experience:
- All operations should provide loading indicators
- Error states should be handled gracefully
- Complex operations should have confirmation dialogs

### Data Integrity:
- Implement data backup before major operations
- Include versioning for save file format
- Validate data on load operations

---
**Last Updated**: ${18/10/2025}
**Project**: USM APU Construction Cost Calculator
**Version**: 1.0.0