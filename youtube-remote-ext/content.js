/**
 * YOUTUBE REMOTE EXTENSION - FINAL PRO (ULTIMATE EDITION)
 * - Auto Reconnect (Session Storage)
 * - Slider Seek Support (SEEK_TO)
 * - Shorts Thumbnail Support
 * - Block Scope Fixes
 */

(() => {
    let socket = null;
    let roomCode = null;
    let stateInterval = null;
    let connectionStatus = "WAITING"; 

    function connectWebSocket() {
        socket = new WebSocket('wss://youtube-remote-server.fly.dev');

        socket.onopen = () => {
            console.log("🟢 [YT Remote] Connected → creating room...");
            createRoom();
        };

        socket.onmessage = handleMessage;

        socket.onclose = () => {
            console.log("🔴 [YT Remote] Disconnected → reconnecting...");
            updateUI("DISCONNECTED");
            setTimeout(connectWebSocket, 2000 + Math.random() * 1000); 
        };

        socket.onerror = () => socket.close();
    }

    connectWebSocket();

    // 🏠 CREATE ROOM (Sử dụng Session Storage để giữ mã)
    function createRoom() {
        const savedCode = sessionStorage.getItem('yt_room_code');
        socket.send(JSON.stringify({ type: 'CREATE_ROOM', code: savedCode }));
    }

    // 🎮 HANDLE MESSAGE
    function handleMessage(event) {
        let data;
        try {
            data = JSON.parse(event.data);
        } catch {
            return;
        }

        switch (data.type) {
            case 'ROOM_CREATED':
                roomCode = data.code;
                sessionStorage.setItem('yt_room_code', roomCode); // Lưu lại mã
                console.log("🏠 [YT Remote] Room created:", roomCode);
                showRoomUI(roomCode);
                startSendingState();
                break;
            case 'PARTNER_CONNECTED':
                console.log("📱 [YT Remote] App connected!");
                connectionStatus = "CONNECTED";
                updateUI();
                break;
            case 'PARTNER_DISCONNECTED':
                console.log("📱 [YT Remote] App disconnected!");
                connectionStatus = "WAITING";
                updateUI();
                break;
            case 'COMMAND':
                handleCommand(data.command, data.value);
                break;
        }
    }

    // 🎮 HANDLE COMMAND
    function handleCommand(command, value) {
        const video = document.querySelector('.video-stream.html5-main-video') || document.querySelector('video');
        const moviePlayer = document.querySelector('#movie_player');

        switch (command) {
            case 'SKIP_AD': {
                if (moviePlayer && moviePlayer.classList.contains('ad-showing') && video) {
                    video.currentTime = video.duration || 9999;
                }
                const btn = document.querySelector('.ytp-ad-skip-button, .ytp-ad-skip-button-modern, .ytp-skip-ad-button');
                if (btn) btn.click();
                break;
            }
            case 'PLAY_PAUSE': {
                if (video) video.paused ? video.play() : video.pause();
                break;
            }
            case 'SEEK_TO': {
                // Đảm bảo ép chuẩn kiểu Number để trình duyệt hiểu
                if (video && value !== undefined) {
                    video.currentTime = Number(value); 
                }
                break;
            }
            case 'SEEK_LEFT': {
                if (video) video.currentTime = Math.max(video.currentTime - 5, 0);
                break;
            }
            case 'SEEK_RIGHT': {
                if (video) video.currentTime = Math.min(video.currentTime + 5, video.duration || 9999);
                break;
            }
            case 'NEXT_VIDEO': {
                const nextBtn = document.querySelector('.ytp-next-button');
                if (nextBtn) nextBtn.click();
                break;
            }
            case 'PREV_VIDEO': {
                const prevBtn = document.querySelector('.ytp-prev-button');
                if (prevBtn && prevBtn.style.display !== 'none') prevBtn.click();
                else window.history.back();
                break;
            }
            case 'RELOAD_YOUTUBE': {
                // 🔥 Đóng kết nối lập tức để Server xóa phòng cũ ngay
                if (socket) socket.close(); 
                
                // Trì hoãn 0.1 giây rồi mới F5 để hệ thống kịp xử lý
                setTimeout(() => {
                    window.location.reload();
                }, 100);
                break;
            }
            case 'VOLUME_UP': {
                if (video) { video.volume = Math.min(video.volume + 0.1, 1); if (video.muted) video.muted = false; }
                break;
            }
            case 'VOLUME_DOWN': {
                if (video) video.volume = Math.max(video.volume - 0.1, 0);
                break;
            }
            case 'MUTE_UNMUTE': {
                if (video) video.muted = !video.muted;
                break;
            }
        }
    }

    // 📡 SEND STATE
    function startSendingState() {
        if (stateInterval) clearInterval(stateInterval);

        stateInterval = setInterval(() => {
            sendYouTubeState();
        }, 1000);
    }

    function sendYouTubeState() {
        const video = document.querySelector('.video-stream.html5-main-video') || document.querySelector('video');
        const moviePlayer = document.querySelector('#movie_player');

        if (!video || socket.readyState !== WebSocket.OPEN) return;

        const isAdShowing = moviePlayer && moviePlayer.classList.contains('ad-showing');
        const skipBtn = document.querySelector('.ytp-ad-skip-button, .ytp-ad-skip-button-modern, .ytp-skip-ad-button');
        const adText = document.querySelector('.ytp-ad-preview-text, .ytp-ad-text')?.innerText || "";
        
        let videoId = new URLSearchParams(window.location.search).get('v') || "";
        if (!videoId && window.location.pathname.startsWith('/shorts/')) {
            videoId = window.location.pathname.split('/')[2] || "";
        }

        socket.send(JSON.stringify({
            type: 'YOUTUBE_STATE',
            volume: Math.round(video.volume * 100),
            isMuted: video.muted,
            isAdShowing: isAdShowing,
            adTimeLeft: adText,
            canSkipAd: !!(skipBtn && skipBtn.offsetParent !== null),
            videoTitle: document.title.replace(" - YouTube", ""),
            videoId: videoId,
            currentTime: video.currentTime,
            duration: video.duration || 1
        }));
    }

    // 🖥️ UI
    function showRoomUI(code) {
        let existing = document.getElementById('yt-remote-room');
        if (existing) existing.remove();

        const div = document.createElement('div');
        div.id = 'yt-remote-room';

        div.innerHTML = `
            <div id="yt-remote-box" style="
                position: fixed;
                top: 15px;
                right: 210px;
                z-index: 999999;
                background: rgba(0,0,0,0.85);
                color: white;
                padding: 14px 20px;
                border-radius: 14px;
                font-size: 18px;
                font-weight: bold;
                box-shadow: 0 0 15px rgba(0,0,0,0.6);
                transition: all 0.3s ease;
                pointer-events: none; 
                user-select: none;
            ">
                📱 CODE: <span style="color: #ffb300;">${code}</span>
                <div id="yt-status" style="
                    font-size: 12px;
                    margin-top: 6px;
                    color: orange;
                    letter-spacing: 0.5px;
                ">
                    ⏳ Waiting for connection...
                </div>
            </div>
        `;

        document.body.appendChild(div);
    }

    // 🎨 UPDATE UI
    function updateUI(forceState = null) {
        const statusDiv = document.getElementById('yt-status');
        const box = document.getElementById('yt-remote-box');

        if (!statusDiv || !box) return;

        const state = forceState || connectionStatus;

        if (state === "CONNECTED") {
            statusDiv.innerText = "🟢 Connected";
            statusDiv.style.color = "#00ff88";
            box.style.boxShadow = "0 0 20px rgba(0,255,136,0.4)";
        } 
        else if (state === "DISCONNECTED") {
            statusDiv.innerText = "🔴 Reconnecting...";
            statusDiv.style.color = "#ff5252";
            box.style.boxShadow = "0 0 15px rgba(255,82,82,0.4)";
        } 
        else {
            statusDiv.innerText = "⏳ Waiting for connection...";
            statusDiv.style.color = "orange";
            box.style.boxShadow = "0 0 15px rgba(0,0,0,0.6)";
        }
    }

})();