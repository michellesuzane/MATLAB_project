
What This App Does

This app simulates launching a projectile in 3D space over a building. You can enter your starting position, the building's size and distance, and either:
• Test your own launch: Enter a speed and angle to calculate the Max Height and Time of Flight, and see if the projectile clears the building or crashes into it.
• Auto-solve the launch: Let the app automatically find the minimum speed and angle needed to clear the building safely.

Key Features

• 3D View: Draws the curved flight path and the 3D building block, letting you click and drag to rotate the view from any angle.
• Automatic Path Finder (Plot With GUI / External): Tests angles from 5° to 85° to find the exact speed needed to clear the building.
• Collision Warnings (Calculate): Checks if the projectile hits the building and pops up a warning message instead of drawing a broken path.
• Two Plot Modes: Displays the graph directly inside the app window or opens it in a separate pop-up window.

Challenges I Faced & How I Fixed Them


1. Fixing the 3D Axes

• The Problem: In 2D graphs, y is up and down. When I switched to MATLAB's 3D plot (plot3), putting height on the y-axis made the projectile fly sideways across the floor instead of going up and over the building.
• The Fix: I swapped the axes so x is forward distance, y is width/depth, and z is vertical height, making the projectile arc cleanly over the 3D building.

2. Catching Roof Collisions (Not Just the Front Wall)

• The Problem: At first, my code only checked if the projectile cleared the front wall of the building. Sometimes it cleared the front edge, dipped down, and crashed straight through the back half of the roof.
• The Fix: I updated the code to check the projectile's height at 50 points across the entire roof—from the front wall to the back edge—so it catches any collision and shows a warning alert.

3. Other Edge Cases Handled

• Zero-Size Buildings: If someone leaves the building's width or depth at 0, it turns invisible or flat. I added a default minimum size so the 3D block always shows up properly.
• Impossible Launches: If a building is too tall or too close for any angle to clear it, the app stops and shows a warning instead of plotting a broken 0 m/s line.
• GitHub File Preview: GitHub can't display .mlapp files in the browser, so I exported the code as a clean .m file (app1_exportedfinal.m) that anyone can read and run right away.
