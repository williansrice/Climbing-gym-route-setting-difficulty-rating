# Climbing Gym Route Setting Difficulty Rating

A blockchain-based platform for indoor climbing facilities to document climbing routes, assign difficulty grades, track wall features, schedule route rotations, and maintain member engagement through transparent and verifiable route management.

## Overview

This smart contract system provides a decentralized solution for climbing gym operations, enabling route setters to create and manage climbing routes, assign accurate difficulty ratings, document hold placements, coordinate route rotations, and keep members engaged with fresh climbing challenges.

## Features

### Route Management
- Create and document new climbing routes with detailed metadata
- Track route locations on gym walls and zones
- Record hold types, colors, and sequences
- Maintain route history and modification logs
- Support for boulder, top-rope, and lead climbing styles

### Difficulty Rating System
- Implement industry-standard grading scales (V-scale, YDS, Font)
- Track consensus difficulty from climber feedback
- Adjust grades based on community ratings
- Document grade justifications and setter notes
- Support for grade ranges and plusses/minuses

### Route Rotation Scheduling
- Plan and coordinate route setting sessions
- Track route age and climbing frequency
- Schedule retirements based on usage metrics
- Optimize wall space allocation
- Coordinate setter assignments

### Member Engagement Tracking
- Record route attempts and completions
- Track member progression over time
- Generate personalized route recommendations
- Monitor gym traffic and popular routes
- Collect feedback and ratings from climbers

### Hold Inventory Management
- Catalog hold types, sizes, and conditions
- Track hold usage across routes
- Schedule hold cleaning and maintenance
- Optimize hold distribution on walls
- Monitor hold lifecycle and replacement needs

## Smart Contract Architecture

### Data Structures

**Routes**
- Route ID and name
- Setter information and creation date
- Wall location and zone assignment
- Climbing style (boulder/top-rope/lead)
- Difficulty grade and consensus rating
- Hold sequence and color coding
- Active status and retirement date

**Difficulty Grades**
- Initial setter grade
- Community consensus grade
- Number of ratings and average score
- Grade adjustment history
- Difficulty justification notes

**Route Attempts**
- Member ID and route ID
- Attempt timestamp
- Success/failure status
- Number of attempts
- Feedback and rating (1-5 stars)

**Rotation Schedule**
- Scheduled setting sessions
- Assigned setters and walls
- Target number of new routes
- Retirement candidates
- Completion status

**Hold Inventory**
- Hold ID and type (crimp, jug, sloper, pinch)
- Size and shape characteristics
- Current location (wall/zone)
- Condition rating
- Usage count and last cleaning date

### Core Functions

**Route Creation**
- Create new routes with full metadata
- Assign initial difficulty grades
- Document hold placements
- Set activation dates

**Difficulty Management**
- Record climber feedback on grades
- Calculate consensus difficulty
- Adjust grades based on community input
- Track grade history

**Route Rotation**
- Schedule setting sessions
- Mark routes for retirement
- Activate new routes
- Archive retired route data

**Member Progression**
- Record route attempts
- Track completion rates
- Calculate performance metrics
- Generate recommendations

**Analytics & Reporting**
- Route popularity statistics
- Grade distribution analysis
- Setter productivity metrics
- Member engagement trends

## Technical Specifications

### Blockchain Platform
Built on Stacks blockchain using Clarity smart contracts for transparent, immutable route documentation and community-driven difficulty consensus.

### Grading Systems Supported
- V-scale (bouldering): V0 to V17
- Yosemite Decimal System (roped): 5.5 to 5.15d
- Fontainebleau: 1 to 9a+
- Configurable custom scales

### Access Control
Role-based permissions for:
- Route setters (create and manage routes)
- Gym administrators (system configuration)
- Members (attempt logging and feedback)
- Managers (analytics and reporting)

## Usage

### For Route Setters
1. Document new routes with holds and grades
2. Review community feedback on difficulty
3. Adjust grades based on consensus
4. Plan and execute route rotations
5. Track setting productivity

### For Gym Members
1. Browse available routes by difficulty
2. Log attempts and completions
3. Provide feedback on grades and quality
4. Track personal progression
5. Discover recommended routes

### For Gym Managers
1. Monitor route inventory and freshness
2. Schedule setting sessions
3. Analyze member engagement metrics
4. Optimize wall space utilization
5. Generate performance reports

## Benefits

### Transparency
All route data recorded on-chain provides verifiable history and community-driven grading consensus.

### Accurate Grading
Community feedback ensures difficulty ratings reflect actual climbing experience rather than setter bias.

### Member Retention
Fresh routes and personalized recommendations keep members engaged and progressing.

### Data-Driven Decisions
Analytics inform optimal rotation schedules and setting priorities.

### Accountability
Immutable records of route creations and modifications ensure setter accountability.

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet configured
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/Climbing-gym-route-setting-difficulty-rating.git

# Navigate to project directory
cd Climbing-gym-route-setting-difficulty-rating

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run test suite
clarinet test

# Run specific test file
clarinet test tests/route-setter-coordinator_test.ts
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Interface

### Public Functions
- `create-route` - Document new climbing route
- `update-route-grade` - Adjust difficulty rating
- `record-attempt` - Log member climb attempt
- `rate-route` - Submit route feedback
- `schedule-rotation` - Plan setting session
- `retire-route` - Deactivate old route

### Read-Only Functions
- `get-route-details` - Retrieve route information
- `get-route-rating` - Get consensus difficulty
- `get-member-stats` - Fetch climber progression
- `get-active-routes` - List available routes
- `get-rotation-schedule` - View upcoming setting sessions

## Security Considerations

- Access controls prevent unauthorized route modifications
- Grade adjustments require minimum feedback threshold
- Attempt logging restricted to gym members
- Setter assignments verified by management
- Input validation on all parameters

## Future Enhancements

- Mobile app integration for route scanning (QR codes)
- Photo/video documentation of routes
- Social features (comments, beta sharing)
- Gamification with achievements and leaderboards
- Integration with climbing league competitions
- AI-powered grade predictions
- Virtual route visualization

## License

MIT License - see LICENSE file for details

## Support

For questions or issues, please open a GitHub issue or contact the development team.

## Contributing

Contributions welcome! Please read CONTRIBUTING.md for guidelines.

---

**Built with Clarity on Stacks Blockchain**
