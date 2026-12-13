-- Real keyboard and video only. No patches to the running game.
local cpu=manager.machine.devices[':maincpu']
local m=cpu.spaces.program
local function r(a) return m:read_u8(a) end
local function position()
    return string.format('%02x%02x%02x%02x',r(0x8cc),r(0x8cd),r(0x9c3),r(0x9c4))
end
local scenario=os.getenv('SCENARIO')
local keys={[59]=' ',[61]='s',[63]='1',[66]=' ',[75]='z',[78]='\27',
              [80]='s',[83]='r',[85]='w',[88]='f',[90]='m',[93]='\27',[95]='q'}
local checks={[40]='loading',[58]='story',[61]='menu',[63]='level',[65]='entrance',[70]='walk',
              [77]='dungeon',[80]='help',[82]='saved',[84]='return',[92]='fight',[98]='exit'}
if scenario=='resume' then
    keys={[57]=' ',[59]='r',[65]='w',[71]='\27',[73]='q'}
    checks={[59]='resume-menu',[63]='loaded',[69]='walk',[73]='help',[76]='exit'}
elseif scenario=='credits' then
    keys={[57]=' ',[59]='c',[67]='\27',[70]='q',[74]='a',[75]='z',[76]='\r'}
    checks={[61]='illustration',[66]='credits',[70]='back',[73]='exit',[85]='loading',[124]='again'}
end
local function textRow(y)
    local addr = 0x400 + (y % 8)*128 + (y // 8)*40
    local row=''
    for i=0,39 do
        row=row..string.char(r(0x10000+addr+i)&127,r(addr+i)&127)
    end
    return row
end
local function file(name,value)
    local f=assert(io.open(name,'w'))
    f:write(value)
    f:close()
end
local function verify(label,line)
    local shr=(r(0xe0c029)&0x80)~=0
    if label=='loading' or label=='illustration' then
        assert(shr, 'Expected original SHR artwork')
    elseif label=='menu' or label=='resume-menu' or label=='back' then
        local msg=label=='menu' and 'no saved game' or 'Resume an old game'
        assert(not shr and textRow(8):find(msg,1,true), textRow(8))
    elseif label=='story' or label=='again' then
        assert(not shr and textRow(2):find('Professor'), textRow(2))
    elseif label=='level' then
        assert(textRow(13):find('difficulty'),textRow(13))
    elseif label=='credits' then
        assert(not shr and textRow(3):find('#'), textRow(3))
    elseif label=='help' or label=='saved' then
        assert(textRow(20):find('Save Game'),textRow(20))
        if scenario=='start' and label=='help' then file('position',position()) end
    elseif label=='exit' then
        assert(line:find('/AZTECSONIQ',1,true), 'Missing ProDOS selector')
    else
        assert(not shr, 'Expected 8-bit video mode')
        if label=='entrance' then
            assert(r(0x8cc)==255 and r(0x9c3)==7)
        elseif label=='walk' and scenario=='start' then
            assert(r(0x9c3)>7)
        else
            assert(r(0x8cc)<8, 'Tomb missing')
        end
        if label=='loaded' then
            local f=assert(io.open('position','r'))
            assert(f:read('*l')==position(),'Saved position changed')
            f:close()
        end
    end
end
local step=1
local failed=false
emu.register_frame_done(function()
    if failed or manager.machine.time:as_double()<step then return end
    local label=checks[step]
    if label then
        for _,s in pairs(manager.machine.screens) do
            assert(not s:snapshot(scenario..'-'..label..'.png'))
            break
        end
        local line=''
        for i=0,39 do line=line..string.char(r(0x400+i)&127) end
        print(label,position(),string.format('%02x:%04x %02x',cpu.state.PB.value,cpu.state.PC.value&0xffff,r(0xe0c029)),(line:gsub('%c','?')))
        failed=true
        verify(label,line)
        failed=false
        if label==(scenario=='credits' and 'again' or 'exit') then
            file(scenario..'.ok','PASS\n')
        end
    end
    if keys[step] then manager.machine.natkeyboard:post(keys[step]) end
    step=step+1
end)
