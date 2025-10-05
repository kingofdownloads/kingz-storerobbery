// Wire Cut game implementation
function initWireCutGame(options) {
    const difficulty = options.difficulty || 'medium';
    const wireCount = options.wires || 5;
    const time = options.time || 30000;
    
    // Set up the wires container
    const wiresContainer = document.getElementById('wires');
    wiresContainer.innerHTML = '';
    
    // Wire colors
    const wireColors = ['red', 'blue', 'green', 'yellow', 'white'];
    
    // Create wires
    const wires = [];
    for (let i = 0; i < wireCount; i++) {
        const wire = document.createElement('div');
        const color = wireColors[Math.floor(Math.random() * wireColors.length)];
        wire.className = `wire ${color}`;
        wire.dataset.index = i;
        wiresContainer.appendChild(wire);
        
        wires.push({
            element: wire,
            color: color,
            cut: false
        });
    }
    
    // Determine which wires need to be cut based on difficulty
    const wiresToCut = [];
    if (difficulty === 'easy') {
        // In easy mode, always cut the red wires
        wires.forEach((wire, index) => {
            if (wire.color === 'red') {
                wiresToCut.push(index);
            }
        });
        
        // If no red wires, cut the first wire
        if (wiresToCut.length === 0) {
            wiresToCut.push(0);
        }
    } else if (difficulty === 'medium') {
        // In medium mode, cut blue and green wires
        wires.forEach((wire, index) => {
            if (wire.color === 'blue' || wire.color === 'green') {
                wiresToCut.push(index);
            }
        });
        
        // If no blue or green wires, cut the last wire
        if (wiresToCut.length === 0) {
            wiresToCut.push(wires.length - 1);
        }
    } else {
        // In hard mode, cut the first, middle, and last wires
        wiresToCut.push(0);
        wiresToCut.push(Math.floor(wires.length / 2));
        wiresToCut.push(wires.length - 1);
        
                // Remove duplicates
        const uniqueWiresToCut = [...new Set(wiresToCut)];
        wiresToCut.length = 0;
        wiresToCut.push(...uniqueWiresToCut);
    }
    
    // Set up game variables
    let cutWires = [];
    let gameOver = false;
    
    // Handle wire click
    const handleWireClick = (e) => {
        if (gameOver) return;
        
        const wireIndex = parseInt(e.target.dataset.index);
        const wire = wires[wireIndex];
        
        if (wire.cut) return;
        
        // Cut the wire
        wire.cut = true;
        wire.element.classList.add('cut');
        cutWires.push(wireIndex);
        
        // Play sound via FiveM NUI callback
        fetch(`https://${resourceName}/playSound`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                sound: 'cut'
            })
        }).catch(error => console.error('Error playing sound:', error));
        
        // Check if the wrong wire was cut
        if (!wiresToCut.includes(wireIndex)) {
            // Game over - failure
            gameOver = true;
            
            // Play fail sound
            fetch(`https://${resourceName}/playSound`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    sound: 'fail'
                })
            }).catch(error => console.error('Error playing sound:', error));
            
            // Show which wires should have been cut
            wiresToCut.forEach(index => {
                if (!cutWires.includes(index)) {
                    wires[index].element.style.boxShadow = '0 0 10px #4CAF50';
                }
            });
            
            setTimeout(() => {
                cleanupEventListeners();
                closeGame(false);
            }, 1500);
            
            return;
        }
        
        // Check if all required wires have been cut
        const allCut = wiresToCut.every(index => cutWires.includes(index));
        if (allCut) {
            // Game over - success
            gameOver = true;
            
            // Play success sound
            fetch(`https://${resourceName}/playSound`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    sound: 'success'
                })
            }).catch(error => console.error('Error playing sound:', error));
            
            setTimeout(() => {
                cleanupEventListeners();
                closeGame(true);
            }, 1000);
        }
    };
    
    // Add click event listeners to wires
    wires.forEach(wire => {
        wire.element.addEventListener('click', handleWireClick);
    });
    
    // Set up game timer
    const gameTimer = setTimeout(() => {
        if (!gameOver) {
            gameOver = true;
            cleanupEventListeners();
            closeGame(false);
        }
    }, time);
    
    // Function to clean up event listeners
    function cleanupEventListeners() {
        wires.forEach(wire => {
            wire.element.removeEventListener('click', handleWireClick);
        });
        clearTimeout(gameTimer);
    }
    
    // Return cleanup function
    return cleanupEventListeners;
}
