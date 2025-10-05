// Memory Game implementation
function initMemoryGame(options) {
    const difficulty = options.difficulty || 'medium';
    const gridSize = options.gridSize || 4;
    const showTime = options.showTime || 4000;
    const time = options.time || 30000;
    
    // Set up the memory grid
    const memoryGrid = document.getElementById('memory-grid');
    memoryGrid.innerHTML = '';
    memoryGrid.style.gridTemplateColumns = `repeat(${gridSize}, 1fr)`;
    
    // Set up game variables
    let sequence = [];
    let playerSequence = [];
    let isShowingSequence = true;
    let currentIndex = 0;
    let gameOver = false;
    
    // Create grid cells
    const cells = [];
    for (let i = 0; i < gridSize * gridSize; i++) {
        const cell = document.createElement('div');
        cell.className = 'memory-cell';
        cell.dataset.index = i;
        memoryGrid.appendChild(cell);
        cells.push(cell);
        
        cell.addEventListener('click', () => handleCellClick(i));
    }
    
    // Generate sequence based on difficulty
    const sequenceLength = difficulty === 'easy' ? 4 : (difficulty === 'medium' ? 6 : 8);
    for (let i = 0; i < sequenceLength; i++) {
        sequence.push(Math.floor(Math.random() * (gridSize * gridSize)));
    }
    
    // Show sequence
    showSequence();
    
    // Handle cell click
    function handleCellClick(index) {
        if (gameOver || isShowingSequence) return;
        
        const cell = cells[index];
        
        // Highlight the clicked cell
        cell.classList.add('selected');
        setTimeout(() => {
            cell.classList.remove('selected');
        }, 300);
        
        // Play sound
        fetch(`https://${resourceName}/playSound`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ sound: 'move' })
        }).catch(() => {});
        
        // Check if the click matches the sequence
        if (index === sequence[currentIndex]) {
            // Correct
            currentIndex++;
            
            // Check if sequence is complete
            if (currentIndex >= sequence.length) {
                // Success
                gameOver = true;
                
                // Play success sound
                fetch(`https://${resourceName}/playSound`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ sound: 'success' })
                }).catch(() => {});
                
                // Show success animation
                cells.forEach(cell => {
                    cell.classList.add('highlight');
                });
                
                setTimeout(() => {
                    cleanupEventListeners();
                    closeGame(true);
                }, 1500);
            }
        } else {
            // Incorrect
            gameOver = true;
            
            // Play fail sound
            fetch(`https://${resourceName}/playSound`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ sound: 'fail' })
            }).catch(() => {});
            
            // Show error animation
            cell.classList.add('error');
            cells[sequence[currentIndex]].classList.add('highlight');
            
            setTimeout(() => {
                cleanupEventListeners();
                closeGame(false);
            }, 1500);
        }
    }
    
    // Show sequence to memorize
    function showSequence() {
        isShowingSequence = true;
        currentIndex = 0;
        
        // Show "Memorize" message
        const instructions = document.querySelector('#memorygame-game .key-prompt');
        instructions.textContent = 'Memorize the pattern';
        
        // Highlight cells in sequence
        let i = 0;
        const intervalId = setInterval(() => {
            if (i > 0) {
                cells[sequence[i - 1]].classList.remove('highlight');
            }
            
            if (i < sequence.length) {
                cells[sequence[i]].classList.add('highlight');
                
                // Play sound
                fetch(`https://${resourceName}/playSound`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ sound: 'move' })
                }).catch(() => {});
                
                i++;
            } else {
                clearInterval(intervalId);
                
                // Hide all highlights
                setTimeout(() => {
                    cells.forEach(cell => {
                        cell.classList.remove('highlight');
                    });
                    
                    // Update instructions
                    instructions.textContent = 'Repeat the pattern';
                    
                    isShowingSequence = false;
                }, 500);
            }
        }, 1000);
    }
    
    // Set up game timer
    const gameTimer = setTimeout(() => {
        if (!gameOver) {
            gameOver = true;
            
            // Play fail sound
            fetch(`https://${resourceName}/playSound`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ sound: 'fail' })
            }).catch(() => {});
            
            setTimeout(() => {
                cleanupEventListeners();
                closeGame(false);
            }, 500);
        }
    }, time);
    
    // Function to clean up event listeners
    function cleanupEventListeners() {
        cells.forEach((cell, index) => {
            cell.removeEventListener('click', () => handleCellClick(index));
        });
        clearTimeout(gameTimer);
    }
    
    // Return cleanup function
    return cleanupEventListeners;
}
