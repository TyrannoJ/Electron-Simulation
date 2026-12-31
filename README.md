# Electron Simulation

This is a project to simluate charges, potential and field lines in a static electric field. I made it because I was annoyed with how bad the ones on the web we had to use in school were. To try it out, go 
[here to itch.io](https://tyrannoj.itch.io/electron-simulation). This is a picture of two charges with rendered potential and field lines.

![Example Picture](icon.png)
## Features
- Static and moving charges
- Moving charges are moved by electric forces
- Rendering Electric Potential
- Electric Field lines

## How to 
- There are static charges, which make the field and moving charges that move around in it
- You can select if you want to have positive or negative ones with the flip switches in the menu
- You can place static charges with right click
- You can drag the static charges while holding left click
- You can place moving charges with left click
- You can zoom by scrolling
- You can drag around with middle mouse button
- In the Menu you can also render the potential (which may take a few seconds)
- YOu can also slow time for the moving charges there
- Field lines should be rendered in real time (But they are not that good yet)
- Compasses in the background also show the dirction of the field

## How did I do this
- I used Godot 
- The potential are pixels on a tilemap, the color and brightness is determined by the formula for potential and thresholds I made up, so it looks okay, I'll make them customisable in the future
- The field lines are lines drawn from each charge (that's why they end sometimes)
- I use the basic formulas for force and move rigid bodies with them as moving charges

## to do
- When the mouse gets out of bounds while carrying charges
- A button for plate capacitor configuration
- grid snapping
- let the spectator not go out of bounds
- set color values when moving
- mobile stuff
- real time/movement switch
- make tiles not scenes
- stronger charges
- better field lines
- not cheating auto potential
- deleting charges
- check dual comparison on field lines
- field line directions
