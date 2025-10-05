# Firebase Data Structure

## Collections Structure

### 1. surveys
```
surveys/{surveyId}
{
  id: "tLUX9REy8RCTiaMwtEe5",
  title: "Medical camp Survey",
  questionIDs: ["1678346a-8611-449f-b760-b30f5dc4a599", "22048de4-513d-402a-805e-002bfb361978"],
  isActive: true,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

### 2. questions
```
questions/{questionId}
{
  id: "1678346a-8611-449f-b760-b30f5dc4a599",
  text: "What is your age group?",
  type: "multiple_choice", // or "text"
  options: ["18-25", "26-35", "36-45", "46-55", "55+"] // only for multiple_choice
}
```

### 3. clients/{clientId}/survey_assignments
```
clients/{clientId}/survey_assignments/{assignmentId}
{
  id: "assignment_id",
  surveyId: "tLUX9REy8RCTiaMwtEe5",
  userId: "user_email@example.com",
  assignedAt: timestamp,
  status: "pending", // "pending", "completed", "expired"
  dueDate: timestamp // optional
}
```

### 4. clients/{clientId}/survey_assignments/{assignmentId}/responses
```
clients/{clientId}/survey_assignments/{assignmentId}/responses/{responseId}
{
  responses: {
    "questionId1": "answer1",
    "questionId2": "answer2"
  },
  submittedAt: timestamp
}
```

## User Flow

1. User logs in → Home Screen
2. Home Screen → Survey List Screen (shows assigned surveys)
3. Survey List → Survey Questions Screen (loads questions and allows answering)
4. Submit responses → Updates assignment status to "completed"

## Key Features

- Client-scoped survey assignments
- Progress tracking with status updates
- Support for multiple question types
- Response storage with timestamps
- Minimal data structure for performance
