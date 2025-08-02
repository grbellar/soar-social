# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Soar is an iOS SwiftUI application built with Xcode 16.4. The project follows standard iOS app structure with main app, unit tests, and UI tests targets.

## Architecture

- **Main App**: `Soar/` - Contains the SwiftUI app entry point and views
  - `SoarApp.swift`: Main app entry point using `@main` and `App` protocol
  - `ContentView.swift`: Primary view displaying a simple "Hello, world!" interface
  - `Assets.xcassets/`: App icons and color assets

- **Testing**: 
  - `SoarTests/`: Unit tests using Swift Testing framework (new testing API)
  - `SoarUITests/`: UI tests using XCTest framework

## Build Configuration

- **Target Platform**: iOS 18.5+
- **Swift Version**: 5.0
- **Bundle ID**: sunnyside.Soar
- **Development Team**: 752GK2WJ59
- **Deployment Targets**: iPhone and iPad (Universal)

## Development Commands

### Building and Running
```bash
# Build the project (run from project root)
xcodebuild -project Soar.xcodeproj -scheme Soar -destination "platform=iOS Simulator,name=iPhone 15" build

# Build and run in simulator
open Soar.xcodeproj
# Then use Xcode's build and run (⌘R)
```

### Testing
```bash
# Run unit tests
xcodebuild test -project Soar.xcodeproj -scheme Soar -destination "platform=iOS Simulator,name=iPhone 15" -only-testing:SoarTests

# Run UI tests  
xcodebuild test -project Soar.xcodeproj -scheme Soar -destination "platform=iOS Simulator,name=iPhone 15" -only-testing:SoarUITests

# Run all tests
xcodebuild test -project Soar.xcodeproj -scheme Soar -destination "platform=iOS Simulator,name=iPhone 15"
```

## Key Project Details

- Uses SwiftUI for the user interface with SwiftUI previews enabled
- Unit tests leverage the new Swift Testing framework (`import Testing`)
- UI tests use traditional XCTest framework
- No external dependencies or Package.swift - pure iOS project
- Assets managed through Xcode's asset catalog system

## Development Background

- Creating a native iOS app in Swift similar to Strava, but for travel
- Developer has a Python background and is new to Swift development

## Development Roadmap

  Phase 1: Foundation
  - Basic SwiftUI app structure with TabView
  - Simple flight data models
  - Basic flight list view

  Phase 2: Core Features
  - Add flight form with airport search
  - Data persistence with SwiftData
  - Basic statistics calculations

  Phase 3: Visualization
  - MapKit integration for world map
  - Flight route drawing with great circle paths
  - Beautiful UI polish

  Phase 4: Advanced Features
  - Achievement system
  - Data export/import
  - Enhanced statistics

## Phase 4 Achievements System Details

🏆 Achievement System Highlights:
- 20+ Achievement Types across 5 categories:
  - Distance Milestones: 10K → 1M miles
  - Flight Count: 5 → 500 flights
  - Geography: Countries & continents visited
  - Exploration: Long haul, capitals, islands
  - Experience: Aircraft types, seat classes

🎮 Gamification Features:
- Beautiful Achievement Gallery with progress tracking
- Animated Achievement Notifications with confetti effects
- Real-time Achievement Detection triggered by new flights
- Progress Indicators showing how close you are to next achievements

📊 Enhanced Statistics Dashboard:
- 4 Statistics Tabs: Overview, Geography, Flights, Trends
- Advanced Analytics: Personal records, travel patterns
- Geographic Insights: Continent distribution, top countries/airports
- Flight Analysis: Seat class distribution, aircraft diversity
- Time Trends: Monthly patterns, yearly progress

🎨 Professional UI:
- Trophy Icon in stats nav bar leading to achievements
- Category-based Achievement Organization
- Interactive Charts & Visualizations (custom built without Charts dependency)
- Progress Bars & Completion Indicators

🚀 Achievement System Experience:
- Retroactive achievement unlocking for existing flights
- Instant achievement checking when adding new flights
- Comprehensive progress tracking
- Engaging, Strava-like gamification approach

## Social Feed Integration Plan

Phase 1: Data Models (Foundation)

New Models to Create:
1. SocialPost - Core post model that references existing Flight
  - Links to Flight (relationship)
  - Caption/message from user
  - Creation timestamp
  - Visibility settings (public/friends)
2. PostInteraction - For likes and comments
  - Post reference
  - User identifier (simplified for now)
  - Interaction type (like/comment)
  - Content (for comments)
  - Timestamp

Schema Updates:
- Add new models to SwiftData schema in SoarApp.swift
- Maintain existing Flight model unchanged (no breaking changes)

Phase 2: Core Social Features

Social Feed View:
- New tab in existing TabView (5th tab)
- Display posts in chronological order
- Show flight route visualization in each post
- Like/comment buttons with counts
- Pull-to-refresh functionality

Post Creation:
- "Share Flight" option in existing AddFlightView
- Optional caption/message field
- Automatic post creation when user chooses to share

Post Display Components:
- PostCard: Reusable component showing flight details + social elements
- RoutePreview: Mini map showing flight path (reuse MapView logic)
- InteractionBar: Like/comment buttons with counts

Phase 3: UI Integration

Tab Structure:
- Flights | Map | Feed | Stats | Add Flight
- Feed tab uses existing blue theme and design patterns

Existing Code Reuse:
- Flight route calculations from MapView
- Distance formatting from existing utilities
- Achievement notifications system (for social milestones)
- Existing SwiftData context and queries

Technical Architecture

Data Flow:
1. User adds flight → Optional share to feed
2. Feed pulls all SocialPosts with Flight relationships
3. Display using existing UI components where possible

Integration Points:
- Leverage existing Flight model (no changes needed)
- Reuse DistanceCalculator for route info
- Extend achievement system for social achievements
- Use existing SwiftData container and context

Keeping It Simple:
- No user authentication (posts show as "You" for now)
- No networking/server (local SwiftData only)
- Basic interactions (like/comment) without complex threading
- Hardcoded "friend" interactions for demo purposes

This approach maintains your existing architecture while adding social functionality as a natural extension of flight tracking.