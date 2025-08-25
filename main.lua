-- Borrowing the push library from GD50
push = require 'push'

-- bORROWING THE Class library from GD50
Class = require 'class'

-- Initializing the cars table that contains all the sprites of cars
cars = {
    [1] = love.graphics.newImage('cars/redcar.png'),
    [2] = love.graphics.newImage('cars/bluecar.png'),
    [3] = love.graphics.newImage('cars/greencar.png'),
    [4] = love.graphics.newImage('cars/jadecar.png'),
    [5] = love.graphics.newImage('cars/lgreencar.png'),
    [6] = love.graphics.newImage('cars/orangecar.png'),
    [7] = love.graphics.newImage('cars/pinkcar.png'),
    [8] = love.graphics.newImage('cars/purplecar.png'),
    [9] = love.graphics.newImage('cars/dbluecar.png'),
    [10] = love.graphics.newImage('cars/whitecar.png'),
    [11] = love.graphics.newImage('cars/blackcar.png'),
    [12] = love.graphics.newImage('cars/roadcar.png'),
    [13] = love.graphics.newImage('cars/greycar.png'),
    [14] = love.graphics.newImage('cars/transparentcar.png')
}

-- Setting the carindex to be used to lookup the cars table
carindex = 1

-- The Car Class that contains the logic for car movement, collision and rendering logic
require 'Car'

-- The Contestant Class that contains the logic for Contestant movement and rendering logic
require 'Contestant'

-- Dimensions of the actual window
WINDOW_WIDTH = 470
WINDOW_HEIGHT = 780

-- Dimensions we're trying to emulate with push
VIRTUAL_WIDTH = 188
VIRTUAL_HEIGHT = 312

-- Initializing the background picture
local background = love.graphics.newImage('background.png')

-- Scrolling depends on backgroundScroll
local backgroundScroll = 0

-- Initializing Background scrolling speed
local BACKGROUND_SCROLL_SPEED = 150

-- The looping point is important for the background image repeat infinitely without taking in
local BACKGROUND_LOOPING_POINT = 667

local ground = love.graphics.newImage('ground.png')

local car = Car()

local Contestants = {}

local spawnTimer = 0

score = 0

local filename = 'high.txt'

local highscore = tonumber(love.filesystem.read(filename), 10)

local COUNTDOWN_TIME = 1

local count = 4

local timer = 0

local repeatScroll = 2.2

local gameState = 'title' 

local playedSounds = {}
local soundDelay = 0
local soundDelayTime = 1
local freezeDelay = 0
local freezeDelayTime = 1

carmove = true

local check = 0

local rectcolor = {0, 0, 0, 0.5}

local rectvisible = false

local spriteChangeDelayFrames = 60
local framesSinceLastSpriteChange = 0

paused = false

local stopped = false

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")

    love.window.setTitle('Car Game')

    sounds = {
        ['count'] = love.audio.newSource('sounds/STick.wav', 'static'),
        ['count3'] = love.audio.newSource('sounds/LTick.wav', 'static'),
        ['honk'] = love.audio.newSource('sounds/honk.wav', 'static'),
        ['ending'] = love.audio.newSource('sounds/ending.wav', 'static'),
        ['highscore'] = love.audio.newSource('sounds/highscore.wav', 'static'),
        ['point'] = love.audio.newSource('sounds/point.wav', 'static'),
        ['main'] = love.audio.newSource('sounds/main.wav', 'static'),
        ['crash'] = love.audio.newSource('sounds/crash.wav', 'static'),
        ['start'] = love.audio.newSource('sounds/start.wav', 'static')
    }

    sounds['main']:setLooping(true)
    sounds['main']:play()

    push:setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, WINDOW_WIDTH, WINDOW_HEIGHT, {
        vsync = true,
        fullscreen = false,
        resizable = true
    })
end

function love.resize(w, h)
    push:resize(w, h)
end

function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    end

    if key == 'return' then
        if gameState == 'title' then
            rectvisible = false
            gameState = 'countdown'
        elseif gameState == 'countdown' then
            gameState = 'play'
        end
    end

    if key == 'c' then
        if gameState == 'title' or gameState == 'score' or gameState == 'play' then
            rectvisible = true
        end
    end

    if key == 'e' then
        if gameState == 'title' or gameState == 'score' or gameState == 'play' then
            rectvisible = false
        end
    end

    if key == 'left' or key == 'right' then
        framesSinceLastSpriteChange = spriteChangeDelayFrames
    end

    if key == 'space' then
        if gameState == 'play' or gameState == 'countdown' then 
            if paused then
                paused = false
                if stopped then
                    sounds['count3']:play()
                end
                sounds['main']:play()
            else
                paused = true
                sounds['main']:stop()
            end
        end
    end
end

function love.update(dt)

    if sounds['start']:isPlaying() then
        if paused then
            sounds['start']:stop()
        end
    end

    if sounds['count3']:isPlaying() then
        if paused then
            sounds['count3']:stop()
            stopped = true
        end
    end

    if not paused then

        backgroundScroll = (backgroundScroll + BACKGROUND_SCROLL_SPEED *dt) % BACKGROUND_LOOPING_POINT

        if gameState == 'play' then

            if check == 0 then
                sounds['start']:play()
                check = 1
            end
            
            spawnTimer = spawnTimer + dt

            if spawnTimer > repeatScroll then
                table.insert(Contestants, Contestant())
                spawnTimer = 0
            end

            if score >= 10 and score < 20 then
                repeatScroll = 2.1
            elseif score >= 20 and score < 30 then
                repeatScroll = 2
            elseif score >= 30 and score < 40 then
                repeatScroll = 1.9
            elseif score >= 40 and score < 50 then
                repeatScroll = 1.85
            elseif score >= 50 then
                repeatScroll = 1.75
            end

            car:update()

            for k, Contestant in pairs(Contestants) do

                if not Contestant.scored then
                    if Contestant.y > car.y then
                        score = score + 1
                        sounds['point']:play()
                        Contestant.scored = true
                    end
                end

                Contestant:update(dt)

                if car:collides(Contestant) then

                    carmove = false

                    playedSounds = {}
                    soundDelay = 0
                    soundDelayTime = 1

                    if score > highscore then
                        highscore = score
                        love.filesystem.write(filename, highscore)
                    end

                    if not playedSounds.honk then
                        sounds['main']:stop()
                        sounds['honk']:play()
                        playedSounds.honk = true
                    end

                    Contestant_SCROLL = 0
                    BACKGROUND_SCROLL_SPEED = 0
                    freezeDelay = freezeDelay + dt
                    if freezeDelay >= freezeDelayTime then
                        gameState = 'score'
                    end

                end

                if Contestant.y < -Contestant.height then
                    table.remove(Contestants, k)
                end

            end
        elseif gameState == 'score' then 

            sounds['main']:stop()

            freezeDelay = 0
            freezeDelayTime = 1
            Contestant_SCROLL = 75
            BACKGROUND_SCROLL_SPEED = 150

            if not playedSounds.ending and not sounds['ending']:isPlaying() then
                soundDelay = soundDelay + dt
                if soundDelay >= soundDelayTime then
                    if highscore == score then
                        if highscore > 0 then
                            sounds['highscore']:play()
                            playedSounds.ending = true
                        else
                            sounds['ending']:play()
                            playedSounds.ending = true
                        end
                    else
                        sounds['ending']:play()
                        playedSounds.ending = true
                    end
                end
            end

            if love.keyboard.isDown('return') then
                sounds['main']:play()
                score = 0
                backgroundScroll = 0
                Contestants = {}
                carmove = true
                timer = 0
                count = 4
                spawnTimer = 0
                repeatScroll = 2.2
                car.x = VIRTUAL_WIDTH / 2 - 32
                car.y = VIRTUAL_HEIGHT - car.height - 20
                rectvisible = false
                gameState = 'countdown'
            end

        elseif gameState == 'countdown' then

            if sounds['highscore']:isPlaying() then
                sounds['highscore']:stop()
            end

            if sounds['ending']:isPlaying() then
                sounds['ending']:stop()
            end

            timer = timer + dt

            if timer > COUNTDOWN_TIME then

                if count > 0 then
                    sounds['count']:play()
                end
                timer = timer % COUNTDOWN_TIME
                count = count - 1

                if count == -1 then
                    check = 0
                    count = 4
                    timer = 0
                    gameState = 'play'
                end

                if count == 0 then
                    sounds['count3']:play()
                end
            end

        end
    end
end

function love.draw()
    push:start()

    
    if gameState == 'score' then
        love.graphics.draw(background, 0, 0)
        
        love.graphics.draw(ground, 0, 0)

        love.graphics.draw(ground, VIRTUAL_WIDTH-5, 0)

        love.graphics.setFont(love.graphics.newFont('font.ttf', 24))
        love.graphics.setColor(1, 127/255, 39/255, 1)
        love.graphics.print('Oof! You Lost!', 7, VIRTUAL_HEIGHT / 2 - 55)
        love.graphics.setFont(love.graphics.newFont('font.ttf', 15))
        love.graphics.print('Score: ' .. tostring(score), 65, VIRTUAL_HEIGHT / 2 - 30)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print('Press Enter to Restart', 2, 165)

        if highscore <= score then 
            if highscore > 0 then
                love.graphics.setFont(love.graphics.newFont('font.ttf', 18))
                love.graphics.setColor(0, 1, 0, 1)
                love.graphics.printf('New High Score: ' .. highscore, 4, 205, VIRTUAL_WIDTH ,"center")
            else
                love.graphics.setFont(love.graphics.newFont('font.ttf', 15))
                love.graphics.setColor(1, 0, 0, 1)
                love.graphics.print('Highscore: ' .. highscore, 10, 10)
            end
        else
            love.graphics.setFont(love.graphics.newFont('font.ttf', 15))
            love.graphics.setColor(1, 0, 0, 1)
            love.graphics.print('Highscore: ' .. highscore, 10, 10)
        end

        if rectvisible then
            spritechange()
            love.graphics.setFont(love.graphics.newFont('font.ttf', 10))
            love.graphics.setColor(1, 1, 0, 1)
            love.graphics.print('To close press: E', 10, (VIRTUAL_HEIGHT * 0.75) - 30)
            love.graphics.print('To play press: Enter', 10, (VIRTUAL_HEIGHT * 0.75) - 15)
        else
            love.graphics.setFont(love.graphics.newFont('font.ttf', 10))
            love.graphics.setColor(1, 1, 0, 1)
            love.graphics.print('To change cars press: C', 10, VIRTUAL_HEIGHT - 20)
        end
        
    else
        love.graphics.draw(background, 0, -backgroundScroll)

        love.graphics.draw(ground, 0, 0)

        love.graphics.draw(ground, VIRTUAL_WIDTH-5, 0)

        if gameState == 'play' then

            if love.keyboard.isDown('c') then
                paused = true
            end

            if love.keyboard.isDown('return') then
                rectvisible = false
                paused = false 
            end

            love.graphics.setFont(love.graphics.newFont('font.ttf', 8))
            love.graphics.setColor(0, 1, 1, 1)
            love.graphics.print('To pause press: Space', 10, VIRTUAL_HEIGHT - 10)
            
            for k, Contestant in pairs(Contestants) do 
                Contestant:render()
            end

            car:render()

            love.graphics.setFont(love.graphics.newFont('font.ttf', 15))
            love.graphics.setColor(0, 1, 0, 1)
            love.graphics.print('Score: ' .. tostring(score), 10, 10)

            if rectvisible then
                spritechange()
                love.graphics.setFont(love.graphics.newFont('font.ttf', 10))
                love.graphics.setColor(1, 1, 0, 1)
                love.graphics.print('To close press: E', 10 , (VIRTUAL_HEIGHT * 0.75) - 30)
                love.graphics.print('To play press: Enter', 10, (VIRTUAL_HEIGHT * 0.75) - 15)
            end

        elseif gameState == 'title' then

            love.graphics.setFont(love.graphics.newFont('font.ttf', 24))
            love.graphics.setColor(1, 127/255, 39/255, 1)
            love.graphics.print('Car Game', 7, VIRTUAL_HEIGHT / 2 - 55)
            love.graphics.setFont(love.graphics.newFont('font.ttf', 15))
            love.graphics.print('Press Enter', 85, VIRTUAL_HEIGHT / 2 - 20)
            if rectvisible then
                spritechange()
                love.graphics.setFont(love.graphics.newFont('font.ttf', 10))
                love.graphics.setColor(1, 1, 0, 1)
                love.graphics.print('To close press: E', 10 , (VIRTUAL_HEIGHT * 0.75) - 30)
                love.graphics.print('To play press: Enter', 10, (VIRTUAL_HEIGHT * 0.75) - 15)
            else
                love.graphics.setFont(love.graphics.newFont('font.ttf', 10))
                love.graphics.setColor(1, 0, 0, 1)
                love.graphics.print('To change cars press: C', 10, 10)
                love.graphics.setColor(1,1,1)
                love.graphics.draw(cars[carindex], VIRTUAL_WIDTH / 2 - 32, VIRTUAL_HEIGHT / 2 + 20)
            end
        
        else

            love.graphics.setFont(love.graphics.newFont('font.ttf', 8))
            love.graphics.setColor(0, 1, 1, 1)
            love.graphics.print('To skip count press: Enter', 10, VIRTUAL_HEIGHT - 20)
            love.graphics.print('To pause press: Space', 10, VIRTUAL_HEIGHT - 10)

            if count < 4 and count > 0 then

                love.graphics.setFont(love.graphics.newFont('font.ttf', 70))
                love.graphics.setColor(0, 1, 0, 1)
                love.graphics.printf(tostring(count), 0, 120, VIRTUAL_WIDTH, 'center')

            elseif count == 0 then
                love.graphics.setFont(love.graphics.newFont('font.ttf', 70))
                love.graphics.setColor(0, 1, 0, 1)
                love.graphics.printf('GO!', 0, 120, VIRTUAL_WIDTH, 'center')
            end
        end
    end

    push:finish()
end

function spritechange()

    if framesSinceLastSpriteChange > spriteChangeDelayFrames then
        if love.keyboard.isDown("left") or love.keyboard.isDown('a') then
            carindex = carindex - 1
            if carindex < 1 then
                carindex = 14
            end
        elseif love.keyboard.isDown('right') or love.keyboard.isDown('d') then
            carindex = carindex + 1
            if carindex > 14 then
                carindex = 1
            end
        end
        car.image = cars[carindex]
        framesSinceLastSpriteChange = 0
    else
        framesSinceLastSpriteChange = framesSinceLastSpriteChange + 1
    end

    local triangle1Vertices = {10, VIRTUAL_HEIGHT / 2, 15, (VIRTUAL_HEIGHT / 2) - 5, 15, (VIRTUAL_HEIGHT / 2) + 5}
    local triangle2Vertices = {VIRTUAL_WIDTH - 10, VIRTUAL_HEIGHT / 2, VIRTUAL_WIDTH - 15, (VIRTUAL_HEIGHT / 2) - 5, VIRTUAL_WIDTH - 15, (VIRTUAL_HEIGHT / 2) + 5}
    love.graphics.setColor(rectcolor)
    love.graphics.rectangle("fill", 0, VIRTUAL_HEIGHT/4, VIRTUAL_WIDTH, VIRTUAL_HEIGHT / 2)
    love.graphics.setColor(1, 1, 0, 1)
    love.graphics.polygon('fill', triangle1Vertices)
    love.graphics.polygon('fill', triangle2Vertices)
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(cars[carindex], VIRTUAL_WIDTH / 4 + 14, VIRTUAL_HEIGHT / 3 + 20)

    if carindex == 14 then
        love.graphics.setFont(love.graphics.newFont('font.ttf', 10))
        love.graphics.setColor(1, 0, 0, 1)
        love.graphics.print('(Transparent Car)', 10, (VIRTUAL_HEIGHT * 0.25) + 5)
    end
end