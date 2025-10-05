// Main script for handling minigames
let currentGame = null;
let gameOptions = {};
let gameTimer = null;
let cleanupFunction = null;

// Get the resource name
const resourceName = window.GetParentResourceName ? window.GetParentResourceName() : 'kingz-minigames';

// Debug mode
const DEBUG_MODE = true;

// Debug logging function
function debugLog(...args) {
    if (DEBUG_MODE) {
        console.log('[kingz-minigames]', ...args);
    }
}

// Listen for messages from the client script
window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.action === 'open') {
        openGame(data.game, data.options);
    } else if (data.action === 'close') {
        closeGame(false, true);
    }
});

// Function to open a minigame
function openGame(game, options) {
    try {
        // Clean up any existing game first
        if (currentGame) {
            closeGame(false, true);
        }
        
        currentGame = game;
        gameOptions = options || {};
        
        // Show the game container
        document.getElementById('game-container').classList.remove('hidden');
        
        // Hide all game content
        document.querySelectorAll('.game-content').forEach(el => {
            el.classList.add('hidden');
        });
        
        // Show the specific game
        const gameElement = document.getElementById(`${game}-game`);
        if (gameElement) {
            gameElement.classList.remove('hidden');
            
            // Initialize the game
            switch (game) {
                case 'lockpick':
                    cleanupFunction = initLockpickGame(gameOptions);
                    break;
                case 'wirecut':
                    cleanupFunction = initWireCutGame(gameOptions);
                    break;
                case 'safehack':
                    cleanupFunction = initSafeHackGame(gameOptions);
                    break;
                case 'memorygame':
                    cleanupFunction = initMemoryGame(gameOptions);
                    break;
                case 'skillbar':
                    cleanupFunction = initSkillBarGame(gameOptions);
                    break;
                default:
                    debugLog('Unknown game type:', game);
                    closeGame(false, true);
            }
        } else {
            debugLog('Game element not found:', game);
            closeGame(false, true);
        }
    } catch (error) {
        debugLog('Error opening game:', error);
        closeGame(false, true);
    }
}

// Function to close the minigame
function closeGame(success, force = false) {
    try {
        // Clear any active timers
        if (gameTimer) {
            clearTimeout(gameTimer);
            gameTimer = null;
        }
        
        // Run cleanup function if it exists
        if (typeof cleanupFunction === 'function') {
            try {
                cleanupFunction();
            } catch (error) {
                debugLog('Error in cleanup function:', error);
            }
            cleanupFunction = null;
        }
        
        // Hide the game container
        document.getElementById('game-container').classList.add('hidden');
        
        // Send result back to client script
        fetch(`https://${resourceName}/close`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                success: success
            })
        }).catch(error => {
            debugLog('Error sending close event:', error);
            
            // Force close as fallback
            if (!force) {
                setTimeout(() => closeGame(success, true), 500);
            }
        });
        
        // Reset current game
        currentGame = null;
        gameOptions = {};
    } catch (error) {
        debugLog('Error closing game:', error);
        
        // Last resort - try to reset NUI focus
        if (force) {
            try {
                fetch(`https://${resourceName}/forceClose`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({})
                }).catch(() => {});
            } catch (e) {}
        }
    }
}

// Add keyboard event listener for ESC key
document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' && currentGame) {
        closeGame(false);
    }
});

// Function to start a timer
function startTimer(duration, elementId, onComplete) {
    let timeLeft = duration / 1000;
    const timerElement = document.getElementById(elementId);
    
    if (timerElement) {
        timerElement.textContent = timeLeft;
        
        if (gameTimer) {
            clearInterval(gameTimer);
        }
        
        gameTimer = setInterval(() => {
            timeLeft--;
            timerElement.textContent = timeLeft;
            
            if (timeLeft <= 0) {
                clearInterval(gameTimer);
                gameTimer = null;
                if (onComplete) onComplete();
            }
        }, 1000);
    }
}
