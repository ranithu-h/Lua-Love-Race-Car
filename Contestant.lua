Contestant = Class{}

local Contestant_IMAGE = love.graphics.newImage('Contestant.png')

Contestant_SCROLL = 75

function Contestant:init()
    self.y = -65

    local rand = math.random()

    if rand >= 0.5 then
        if score < 30 then
            self.x = VIRTUAL_WIDTH - 70
        elseif score >= 30 and score < 40 then
            self.x = VIRTUAL_WIDTH - 73
        elseif score >= 40 and score < 50 then
            self.x = VIRTUAL_WIDTH - 77
        else
            self.x = VIRTUAL_WIDTH - 80
        end
    else
        if score < 30 then
            self.x = 5
        elseif score >= 30 and score < 40 then
            self.x = 10
        elseif score >= 40 and score < 50 then
            self.x = 15
        else
            self.x = 20
        end
    end

    self.width = Contestant_IMAGE:getWidth()
    self.height = Contestant_IMAGE:getHeight()

    self.scored = false
end

function Contestant:update(dt)
    self.y = self.y + Contestant_SCROLL * dt
end

function Contestant:render()
    love.graphics.setColor(1,1,1,1)
    love.graphics.draw(Contestant_IMAGE, self.x, self.y)
end