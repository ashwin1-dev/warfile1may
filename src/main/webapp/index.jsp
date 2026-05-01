<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>3D KRN1 Neon Runner</title>
    <style>
        body { margin: 0; overflow: hidden; background: #000; font-family: 'Arial', sans-serif; }
        #ui {
            position: absolute; top: 20px; left: 20px; color: #00d2ff;
            z-index: 100; pointer-events: none;
        }
        #instructions {
            position: absolute; bottom: 20px; width: 100%; text-align: center;
            color: white; font-size: 18px; letter-spacing: 2px;
        }
        #score { font-size: 40px; font-weight: bold; text-shadow: 0 0 10px #00d2ff; }
    </style>
</head>
<body>

    <div id="ui">
        <div id="score">Score: 0</div>
        <div>KRN1 3D ENGINE ACTIVE</div>
    </div>
    
    <div id="instructions">USE <b>LEFT</b> & <b>RIGHT</b> ARROW KEYS TO MOVE</div>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"></script>

    <script>
        let scene, camera, renderer, player, obstacles = [];
        let score = 0;
        let speed = 0.2;

        function init() {
            // 1. Scene Setup
            scene = new THREE.Scene();
            camera = new THREE.PerspectiveCamera(75, window.innerWidth / window.innerHeight, 0.1, 1000);
            
            renderer = new THREE.WebGLRenderer({ antialias: true });
            renderer.setSize(window.innerWidth, window.innerHeight);
            document.body.appendChild(renderer.domElement);

            // 2. Lighting (Neon Effect)
            const light = new THREE.PointLight(0x00d2ff, 1, 100);
            light.position.set(0, 5, 10);
            scene.add(light);
            scene.add(new THREE.AmbientLight(0x404040));

            // 3. Player (3D Cube)
            const geometry = new THREE.BoxGeometry(1, 1, 1);
            const material = new THREE.MeshPhongMaterial({ color: 0x00d2ff, emissive: 0x00d2ff });
            player = new THREE.Mesh(geometry, material);
            scene.add(player);

            camera.position.z = 5;
            camera.position.y = 2;
            camera.lookAt(player.position);

            // 4. Ground (Moving Grid)
            const gridHelper = new THREE.GridHelper(100, 50, 0xff0055, 0x222222);
            scene.add(gridHelper);

            window.addEventListener('keydown', movePlayer);
            spawnObstacles();
            animate();
        }

        function movePlayer(e) {
            if (e.key === "ArrowLeft" && player.position.x > -2) player.position.x -= 0.5;
            if (e.key === "ArrowRight" && player.position.x < 2) player.position.x += 0.5;
        }

        function spawnObstacles() {
            setInterval(() => {
                const obsGeo = new THREE.BoxGeometry(0.8, 0.8, 0.8);
                const obsMat = new THREE.MeshPhongMaterial({ color: 0xff0055 });
                const obs = new THREE.Mesh(obsGeo, obsMat);
                obs.position.z = -20;
                obs.position.x = (Math.random() - 0.5) * 5;
                scene.add(obs);
                obstacles.push(obs);
            }, 1000);
        }

        function animate() {
            requestAnimationFrame(animate);

            // Move Obstacles
            obstacles.forEach((obs, index) => {
                obs.position.z += speed;
                
                // Collision Detection
                if (Math.abs(obs.position.z - player.position.z) < 0.5 && 
                    Math.abs(obs.position.x - player.position.x) < 0.5) {
                    alert("GAME OVER! Score: " + Math.floor(score));
                    location.reload();
                }

                if (obs.position.z > 5) {
                    scene.remove(obs);
                    obstacles.splice(index, 1);
                    score += 10;
                    document.getElementById('score').innerText = "Score: " + score;
                }
            });

            // Player Animation
            player.rotation.x += 0.01;
            player.rotation.y += 0.01;

            renderer.render(scene, camera);
        }

        window.addEventListener('resize', () => {
            camera.aspect = window.innerWidth / window.innerHeight;
            camera.updateProjectionMatrix();
            renderer.setSize(window.innerWidth, window.innerHeight);
        });

        init();
    </script>
</body>
</html>
