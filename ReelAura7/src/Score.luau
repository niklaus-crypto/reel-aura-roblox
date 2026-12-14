-- Undertow. Original pitched ostinato and live cue bus built from local Studio sounds.
-- Optional replacement stereo master is in Music. No catalogue IDs are referenced.
local files={tone="volume_slider.ogg",drum="action_jump_land.mp3",foam="impact_water.mp3",drop="impact_explosion_03.mp3",flick="action_jump.mp3"}
local chords={{38,45,53,60,64,69},{34,41,50,57,62,65},{41,48,53,60,64,69},{36,43,52,55,62,67}}
return function(parent,A)
    local voices={}
    local playhead,on,triggers=0,true,{}
    local last,mode,started=-1,nil,0
    for i=1,18 do
        local p=Instance.new("Sound")
        p.Name="Undertow "..i
        p.SoundId="rbxasset://sounds/"..files.tone
        p.Parent=parent
        voices[i]=p
    end
    local function hit(kind,speed,level)
        if not on then return end
        playhead=playhead%#voices+1
        local p=voices[playhead]
        p:Stop()
        p.SoundId="rbxasset://sounds/"..files[kind]
        p.PlaybackSpeed=speed
        p.Volume=level
        p:Play()
    end
    local function note(n,v) hit("tone",2^((n-67)/12),v) end
    local function cue(key,condition,fn)
        if condition and not triggers[key] then triggers[key]=true fn() end
    end
    local function update(t,b,encore)
        local stage=encore and "coda" or b and (b.start and "fight" or "deep") or "port"
        if mode~=stage then
            mode=stage
            last=-1
            triggers={}
            started=b and (b.start and b.start-2.25 or b.begin) or t
            if stage=="fight" then hit("foam",.77,.43)
            elseif stage=="coda" then hit("foam",1.4,.28) note(62,.23) note(69,.18) note(77,.14) end
        end
        local time=t-started
        local pace=stage=="port" and .328 or stage=="fight" and .19 or .24
        local n=math.floor(time/pace)
        if n>last then
            last=n
            local row=chords[1+math.floor(n/8)%4]
            local step=n%8
            if n%4==0 then note(row[1]+(stage=="port" and 12 or 0),.21) end
            if stage~="port" or n%2==0 then
                local part=({3,4,5,4,6,5,3,4})[step+1]
                note(row[part]+(stage=="port" and 12 or 0),stage=="port" and .064 or .12)
            end
            if stage=="fight" and (step==0 or step==3 or step==6) then hit("drum",.63,.27) end
        end
        if stage=="deep" then
            local d=A.look(b)
            cue(1,time>.68,function() hit("flick",.84,.33) end)
            cue(2,time>A.throw-.08,function() hit("foam",1,.4) end)
            for i=1,d.water do
                cue(2+i,time>A.throw+A.sink*(i-.56),function() note(79-i*5,.27) end)
            end
            local elapsed=t-b.cast+b.reveal
            local span=d.tier==7 and 6.3 or d.tier==6 and 4.5 or A.reveal
            cue(9,elapsed>0,function() hit("drum",.43,.28) end)
            cue(10,elapsed>.56*span,function()
                local n=50+(d.id%4)*2
                note(n,.23) note(n+7,.17) note(n+15,.13)
                if d.tier>=6 then hit("drop",d.tier==7 and .65 or .89,.24) end
            end)
            cue(11,d.scale>1 and elapsed>=span,function() hit("drum",.45,.32) note(38,.22) end)
            cue(12,d.mut>0 and t>=b.cast-.86,function() note(64,.19) note(76,.18) hit("flick",1.2,.24) end)
        elseif stage=="fight" then
            if b.dodge then cue("d"..b.dodge,true,function() hit("flick",1.16,.25) end) end
            if b.last then cue("s"..b.last,true,function() hit("drum",.81,.35) note(67,.19) end) end
            for i=1,b.nextHit do
                cue(i,t>=A.wave(b,i),function() hit("foam",1.62,.16) hit("drum",.54,.31) end)
            end
        end
    end
    return update,function()
        on=not on
        if not on then for _,v in voices do v:Stop() end end
        return on
    end
end
