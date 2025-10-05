// Safe Hack game implementation
function initSafeHackGame(options) {
    const difficulty = options.difficulty || 'medium';
    const codeLength = options.numbers || 5;
    const maxAttempts = options.attempts || 5;
    const time = options.time || 30000;
    
    // Set up the safe elements
    const safeCode = document.getElementById('safe-code');
    const safeMessage = document.getElementById('safe-message');
    const safeKeypad = document.getElementById('safe-keypad');
    
    // Clear any existing keypad
    safeKeypad.innerHTML = '';
    
    // Set up game variables
    let currentCode = '';
    let targetCode = '';
    let attempts = 0;
    let gameOver = false;
    
    // Generate target code
    for (let i = 0; i < codeLength; i++) {
        targetCode += Math.floor(Math.random() * 10).toString();
    }
    
    // Create keypad buttons
    for (let i = 1; i <= 9; i++) {
        const button = document.createElement('div');
        button.className = 'keypad-button';
        button.textContent = i;
        button.dataset.number = i;
        safeKeypad.appendChild(button);
        
        button.addEventListener('click', () => handleButtonPress(i));
    }
    
    // Create special buttons (0, clear, enter)
    const zeroButton = document.createElement('div');
    zeroButton.className = 'keypad-button';
    zeroButton.textContent = '0';
    zeroButton.dataset.number = 0;
    zeroButton.addEventListener('click', () => handleButtonPress(0));
    
    const clearButton = document.createElement('div');
    clearButton.className = 'keypad-button';
    clearButton.textContent = 'C';
    clearButton.addEventListener('click', clearInput);
    
    const enterButton = document.createElement('div');
    enterButton.className = 'keypad-button';
    enterButton.textContent = 'E';
    enterButton.addEventListener('click', submitCode);
    
    safeKeypad.appendChild(zeroButton);
    safeKeypad.appendChild(clearButton);
    safeKeypad.appendChild(enterButton);
    
    // Update display
    updateDisplay();
    
    // Handle button press
    function handleButtonPress(number) {
        if (gameOver || currentCode.length >= codeLength) return;
        
        currentCode += number.toString();
        updateDisplay();
        
        // Play button sound
        fetch(`https://${resourceName}/playSound`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ sound: 'move' })
        }).catch(() => {});
        
        // Auto-submit if code is complete
        if (currentCode.length === codeLength) {
            setTimeout(submitCode, 500);
        }
    }
    
    // Clear input
    function clearInput() {
        if (gameOver) return;
        
        currentCode = '';
        updateDisplay();
        
        // Play button sound
        fetch(`https://${resourceName}/playSound`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ sound: 'move' })
        }).catch(() => {});
    }
    
    // Submit code
    function submitCode() {
        if (gameOver || currentCode.length === 0) return;
        
        attempts++;
        
        if (currentCode === targetCode) {
            // Success
            safeMessage.textContent = 'Code Accepted';
            safeMessage.style.color = '#4CAF50';
            gameOver = true;
            
            // Play success sound
            fetch(`https://${resourceName}/playSound`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ sound: 'success' })
            }).catch(() => {});
            
            setTimeout(() => {
                cleanupEventListeners();
                closeGame(true);
            }, 1500);
        } else {
            // Failure
            if (attempts >= maxAttempts) {
                // Out of attempts
                safeMessage.textContent = 'Access Denied';
                safeMessage.style.color = '#f44336';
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
                }, 1500);
            } else {
                // Wrong code, try again
                safeMessage.textContent = `Wrong Code (${attempts}/${maxAttempts})`;
                safeMessage.style.color = '#f44336';
                currentCode = '';
                updateDisplay();
                
                // Play fail sound
                fetch(`https://${resourceName}/playSound`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ sound: 'fail' })
                }).catch(() => {});
                
                // Provide a hint based on difficulty
                if (difficulty === 'easy') {
                    // Show one correct digit
                    const hintIndex = Math.floor(Math.random() * codeLength);
                    safeMessage.textContent += ` (Digit ${hintIndex + 1} is ${targetCode[hintIndex]})`;
                } else if (difficulty === 'medium' && attempts >= Math.floor(maxAttempts / 2)) {
                    // Show if code is higher or lower
                    const isHigher = parseInt(currentCode) > parseInt(targetCode);
                    safeMessage.textContent += ` (Code is ${isHigher ? 'lower' : 'higher'})`;
                }
            }
        }
    }
    
    // Update display
    function updateDisplay() {
        let displayCode = currentCode.padEnd(codeLength, '_');
        safeCode.textContent = displayCode;
    }
    
    // Set up game timer
    const gameTimer = setTimeout(() => {
        if (!gameOver) {
            gameOver = true;
            safeMessage.textContent = 'Time Expired';
            safeMessage.style.color = '#f44336';
            
            // Play fail sound
            fetch(`https://${resourceName}/playSound`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ sound: 'fail' })
            }).catch(() => {});
            
            setTimeout(() => {
                cleanupEventListeners();
                closeGame(false);
            }, 1500);
        }
    }, time);
    
    // Function to clean up event listeners
    function cleanupEventListeners() {
        const buttons = safeKeypad.querySelectorAll('.keypad-button');
        buttons.forEach(button => {
            button.removeEventListener('click', handleButtonPress);
            button.removeEventListener('click', clearInput);
            button.removeEventListener('click', submitCode);
        });
        clearTimeout(gameTimer);
    }
    
    // Return cleanup function
    return cleanupEventListeners;
}
