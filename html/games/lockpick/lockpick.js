// Simplified lockpick game implementation
function initLockpickGame(options) {
    const difficulty = options.difficulty || 'medium';
    const pins = options.pins || 5;
    const time = options.time || 30000;
    
    // Set up the lockpick elements
    const lockpickBar = document.querySelector('.lockpick-bar');
    const lockpickSlider = document.querySelector('.lockpick-slider');
    const lockpickTarget = document.querySelector('.lockpick-target');
    
    // Set up game variables
    let currentPin = 0;
    let isAnimating = true;
    let animationSpeed = difficulty === 'easy' ? 2000 : (difficulty === 'medium' ? 1500 : 1000);
    let targetWidth = difficulty === 'easy' ? 60 : (difficulty === 'medium' ? 40 : 20);
    
    // Position the target zone randomly
    const positionTarget = () => {
        const barWidth = lockpickBar.offsetWidth;
        const randomPosition = Math.random() * (barWidth - targetWidth);
        lockpickTarget.style.width = targetWidth + 'px';
        lockpickTarget.style.left = randomPosition + 'px';
    };
    
    // Start the slider animation
    const startSliderAnimation = () => {
        lockpickSlider.style.animation = 'none'; // Reset animation
        void lockpickSlider.offsetWidth; // Trigger reflow
        lockpickSlider.style.animation = `slide ${animationSpeed}ms linear infinite`;
        isAnimating = true;
    };
    
    // Stop the slider animation
    const stopSliderAnimation = () => {
        lockpickSlider.style.animation = 'none';
        isAnimating = false;
    };
    
    // Handle space key press
    const handleKeyPress = (e) => {
        if (e.code === 'Space' && isAnimating) {
            e.preventDefault(); // Prevent page scrolling
            stopSliderAnimation();
            
            // Get slider and target positions
            const sliderRect = lockpickSlider.getBoundingClientRect();
            const targetRect = lockpickTarget.getBoundingClientRect();
            
            // Check if slider is in target zone
            const success = (sliderRect.left + sliderRect.width/2 >= targetRect.left && 
                            sliderRect.left + sliderRect.width/2 <= targetRect.right);
            
            if (success) {
                // Success
                lockpickSlider.classList.add('success');
                currentPin++;
                
                // Play success sound
                fetch(`https://${resourceName}/playSound`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ sound: 'success' })
                }).catch(() => {});
                
                if (currentPin >= pins) {
                    // Game completed successfully
                    setTimeout(() => closeGame(true), 500);
                } else {
                    // Next pin
                    setTimeout(() => {
                        lockpickSlider.classList.remove('success');
                        positionTarget();
                        startSliderAnimation();
                    }, 500);
                }
            } else {
                // Failure
                lockpickSlider.classList.add('failure');
                
                // Play fail sound
                fetch(`https://${resourceName}/playSound`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ sound: 'fail' })
                }).catch(() => {});
                
                setTimeout(() => closeGame(false), 500);
            }
        }
    };
    
    // Initialize the game
    positionTarget();
    startSliderAnimation();
    
    // Set up event listener
    document.addEventListener('keydown', handleKeyPress);
    
    // Set up game timer
    const gameTimeout = setTimeout(() => closeGame(false), time);
    
    // Return cleanup function
    return function cleanup() {
        document.removeEventListener('keydown', handleKeyPress);
        clearTimeout(gameTimeout);
        stopSliderAnimation();
    };
}
