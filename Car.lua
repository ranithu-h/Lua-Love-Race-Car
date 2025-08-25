Car = Class{}

function Car:init()
    self.image = cars[1]
    self.width = self.image:getWidth()
    self.height = self.image:getHeight()

    self.x = VIRTUAL_WIDTH / 2 - 32
    self.y = VIRTUAL_HEIGHT - 85

    swoosh = love.audio.newSource('sounds/swoosh.wav', 'static')
end

function Car:collides(Contestant)
    if (self.x + 2) + (self.width - 4) >= Contestant.x and self.x + 2 <= Contestant.x + Contestant.width then
        if (self.y + 2) + (self.height - 4) >= Contestant.y and self.y + 2 <= Contestant.y + Contestant.height then
            return true
        end
    end

    return false
end

function Car:update(dt)

    if carmove == true then
        if love.keyboard.isDown('left') or love.keyboard.isDown('a') or love.keyboard.isDown('4') then
            self.x = self.x - 5
            if self.x >= 5 then
                swoosh:play()
            end
            
            if sounds['start']:isPlaying() then
                sounds['start']:stop()
            end
        elseif love.keyboard.isDown('right') or love.keyboard.isDown('d') or love.keyboard.isDown('6') then
            self.x = self.x + 5
            if self.x <= (VIRTUAL_WIDTH - self.width - 5) then
                swoosh:play()
            end

            if sounds['start']:isPlaying() then
                sounds['start']:stop()
            end
        end

        if self.x <= 5 then
            self.x = 5
        end
            
        if self.x >= VIRTUAL_WIDTH - 70 then
            self.x = VIRTUAL_WIDTH - 70
        end
    end
end

function Car:render()
    love.graphics.setColor(1,1,1,1)
    love.graphics.draw(self.image, self.x, self.y)
end