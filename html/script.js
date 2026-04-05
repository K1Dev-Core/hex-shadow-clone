// Listen for NUI messages from Lua
window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.action === 'playJutsuSound') {
        const sound = document.getElementById('jutsuSound');
        sound.volume = 0.5;  // ลดเสียงลง 50%
        sound.currentTime = 0;
        sound.play().catch(err => console.log('Audio play failed:', err));
        
        // Send callback when sound finishes
        sound.onended = function() {
            fetch(`https://${GetParentResourceName()}/jutsuSoundFinished`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({})
            });
        };
    }
    
    if (data.action === 'playCancelSound') {
        const sound = document.getElementById('cancelSound');
        // Create a new audio element for overlapping sounds
        const newSound = sound.cloneNode();
        newSound.volume = 0.5;  // ลดเสียงลง 50%
        newSound.currentTime = 0;
        newSound.play().catch(err => console.log('Audio play failed:', err));
        
        // Remove the element after playing
        newSound.onended = function() {
            newSound.remove();
        };
    }
});

// Register NUI callback for Lua to call
function GetParentResourceName() {
    return window.GetParentResourceName ? window.GetParentResourceName() : 'hex-shadow-clone';
}
