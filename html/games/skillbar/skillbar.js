// Skill Bar game implementation
function initSkillBarGame(options) {
    const difficulty = options.difficulty || 'medium';
    const rounds = options.rounds || 3;
    const time = options.time || 30000;
    
    // Set up difficulty parameters
    let areaSize, perfectAreaSize, speed;
    
    switch(difficulty) {
        case 'easy':
            areaSize = 20;
            perfectAreaSize = 5;
            speed = 0.5;
            break;
        case 'hard':
            areaSize = 10;
            perfectAreaSize = 2;
            speed = 1.5;
            break;
        case 'medium':
        default:
            areaSize = 15;
            perfectAreaSize = 3;
            speed = 1.0;
            break;
    }
    
    // Create the UI
    const container = document.createElement('div');
    container.className = 'skillbar-container';
    
    // Create round indicators
    const roundIndicators = document.createElement('div');
    roundIndicators.className = 'skillbar-rounds';
    
    for (let i = 0; i < rounds; i++) {
        const indicator = document.createElement('div');
        indicator.className = 'skillbar-round';
        roundIndicators.appendChild(indicator);
    }
    
    container.appendChild(roundIndicators);
    
    // Create the skill bar
    const skillBar = document.createElement('div');
    skillBar.className = 'skillbar-bar';
    
    // Create the target area
    const targetArea = document.createElement('div');
    targetArea.className = 'skillbar-target-area';
    targetArea.style.width = `${areaSize}%`;
    
    // Create the perfect area
    const perfectArea = document.createElement('div');
    perfectArea.className = 'skillbar-perfect-area';
    const perfectAreaOffset = (areaSize - perfectAreaSize) / 2;
    perfectArea.style.width = `${perfectAreaSize}%`;
    perfectArea.style.left = `${perfectAreaOffset}%`;
    
    targetArea.appendChild(perfectArea);
    skillBar.appendChild(targetArea);
    
    // Create the icon
    const icon = document.createElement('div');
    icon.className = 'skillbar-icon';
    icon.innerHTML = '<i class="fas fa-fish"></i>';
    skillBar.appendChild(icon);
    
    container.appendChild(skillBar);
    
    // Create instructions
    const instructions = document.createElement('div');
    instructions.className = 'skillbar-instructions';
    instructions.innerHTML = '<div class="key-prompt">Press <span class="key">SPACE</span> when the icon is in the target area</div>';
    container.appendChild(instructions);
    
    // Add to DOM
    document.getElementById('skillbar-game').appendChild(container);
    
    // Game variables
    let currentRound = 0;
    let gameActive = true;
    let targetPosition = 0;
    let movingForward = true;
    let iconPosition = 0;
    
    // Randomize initial positions
    targetPosition = Math.floor(Math.random() * (100 - areaSize));
    targetArea.style.left = `${targetPosition}%`;
    
    iconPosition = Math.floor(Math.random() * 100);
    icon.style.left = `${iconPosition}%`;
    
    // Start moving the target area
    const moveTargetArea = () => {
        if (!gameActive) return;
        
        targetPosition += movingForward ? speed : -speed;
        
        if (targetPosition > 100 - areaSize) {
            targetPosition = 100 - areaSize;
            movingForward = false;
        } else if (targetPosition < 0) {
            targetPosition = 0;
            movingForward = true;
        }
        
        targetArea.style.left = `${targetPosition}%`;
        requestAnimationFrame(moveTargetArea);
    };
    
    // Start the animation
    requestAnimationFrame(moveTargetArea);
    
    // Handle space key press
    const handleKeyPress = (e) => {
        if (e.code === 'Space' && gameActive) {
            e.preventDefault();
            
            // Get positions
            const iconRect = icon.getBoundingClientRect();
            const targetRect = targetArea.getBoundingClientRect();
            const perfectRect = perfectArea.getBoundingClientRect();
            
            // Check if icon is in target area
            const iconCenter = iconRect.left + (iconRect.width / 2);
            const inTarget = iconCenter >= targetRect.left && iconCenter <= targetRect.right;
            const inPerfect = iconCenter >= perfectRect.left && iconCenter <= perfectRect.right;
            
            if (inPerfect) {
                // Perfect hit
                roundIndicators.children[currentRound].classList.add('perfect');
                
                // Play perfect sound
                fetch(`https://${resourceName}/playSound`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ sound: 'perfect' })
                }).catch(() => {});
                
                currentRound++;
                if (currentRound >= rounds) {
                    gameActive = false;
                    setTimeout(() => {
                        cleanupGame();
                        closeGame(true);
                    }, 1000);
                    return;
                }
                
                // Reset for next round
                targetPosition = Math.floor(Math.random() * (100 - areaSize));
                targetArea.style.left = `${targetPosition}%`;
                
            } else if (inTarget) {
                // Success
                roundIndicators.children[currentRound].classList.add('success');
                
                // Play success sound
                fetch(`https://${resourceName}/playSound`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ sound: 'success' })
                }).catch(() => {});
                
                currentRound++;
                if (currentRound >= rounds) {
                    gameActive = false;
                    setTimeout(() => {
                        cleanupGame();
                        closeGame(true);
                    }, 1000);
                    return;
                }
                
                // Reset for next round
                targetPosition = Math.floor(Math.random() * (100 - areaSize));
                targetArea.style.left = `${targetPosition}%`;
                
            } else {
                // Failure
                roundIndicators.children[currentRound].classList.add('failure');
                
                // Play fail sound
                fetch(`https://${resourceName}/playSound`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ sound: 'fail' })
                }).catch(() => {});
                
                gameActive = false;
                setTimeout(() => {
                    cleanupGame();
                    closeGame(false);
                }, 1000);
            }
        }
    };
    
    // Set up event listener
    document.addEventListener('keydown', handleKeyPress);
    
    // Set up game timer
    const gameTimeout = setTimeout(() => {
        if (gameActive) {
            gameActive = false;
            fetch(`https://${resourceName}/playSound`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ sound: 'fail' })
            }).catch(() => {});
            cleanupGame();
            closeGame(false);
        }
    }, time);
    
    // Function to clean up
    function cleanupGame() {
        document.removeEventListener('keydown', handleKeyPress);
        clearTimeout(gameTimeout);
        gameActive = false;
        document.getElementById('skillbar-game').innerHTML = '';
    }
    
    // Return cleanup function
    return cleanupGame;
}
