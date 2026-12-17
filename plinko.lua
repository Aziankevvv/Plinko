-- PLINKO  |  Advanced 3 x 3  |  CC:Tweaked 1.89
-- Generated from src/*.lua with node src/build.cjs
local cfg = {
  bank=6829, atm="casino_1", bankSide="left", wire="right", monitor="top",
  leaderboard=nil, -- optional leaderboard ID, distinct from the bank
  drive=nil, speaker=nil, -- set names here if several share the cable
  protocol="banking", timeout=8, volume=1.3, pinDigits=5,
  maxBet=900, stakes={10,20,50,100,200,300,400,500,700,900}, folder="/.plinko",
}
local floor,abs,min,max=math.floor,math.abs,math.min,math.max
local sub,rep,concat=string.sub,string.rep,table.concat
local function round(x) return floor(x+.5) end
local modes={"LOW","MID","HIGH"}
-- Tenths of the bet, from left edge to centre. Other half is mirrored.
-- Binomial mean 31/32 for each setting. All transfers are whole dollars.
local rates={
  [8]={{40,17,13,10,4},{120,28,13,7,4},{330,42,10,4,2}},
  [10]={{80,32,16,11,9,5},{230,50,20,12,6,5},{648,100,28,8,4,2}},
  [12]={{120,41,20,16,10,9,5},{380,100,40,17,10,7,3},{1770,250,70,19,6,3,2}},
}
local function fresh() return {rows=8,risk=2,stake=1,pot=0} end
local function cost(g) return g.bet or cfg.stakes[g.stake] end
local function rateAt(g,rights)
  return rates[g.rows][g.risk][1+min(rights,g.rows-rights)]
end
local function factor(rate)
  return tostring(floor(rate/10))..(rate%10==0 and "" or "."..(rate%10)).."x"
end
local function payout(bet,rate) return bet/10*rate end
-- path[1] is the launch peg. path[i+1] counts right turns through row i.
-- Neither rendering, sound nor AUTO consumes any of these random draws.
local function outcome(g,choose)
  choose=choose or math.random
  local path={0}
  for i=1,g.rows do path[i+1]=path[i]+choose(2)-1 end
  local bin=path[g.rows+1]
  local rate=rateAt(g,bin)
  return {rows=g.rows,risk=g.risk,stake=g.stake,bet=cost(g),path=path,bin=bin,
    rate=rate,pot=payout(cost(g),rate)}
end
local W,H=114,114
-- Snow, lemon, amber, coral, rose, violet, periwinkle, ice, mint,
-- green, turquoise, indigo, ultramarine, plum, twilight, black navy.
local palette={
  0xf6fcff,0xffe569,0xffa238,0xff593f,0xff3989,0xac62ff,0x729cff,0x56edff,
  0x85ffab,0x16c963,0x16a8be,0x5440ae,0x303871,0x682b73,0x171b41,0x080c23
}
local S={msg=""}
local request,problem,muted,session,blocked=nil,nil,false,0,nil
local noteTimer,tune,refreshTimer,actionTimer
local scene={tick=0,delay=.2}
local function stopAuto() S.auto,S.flow=nil,nil end

-- Password prompt on the computer only. No nested event loop: even while
-- typing, payment confirmations and peripheral events keep being handled.
local admin={}
do
  local salt="4c3ce89f824c035e003a"
  local verifier="6af291346149fb8891ae5b6c93894f3e426be59cdebb30122e3b15be93798725"
  -- SHA-256, one block (20 salt bytes and at most 32 password bytes).
  local function matches(password)
    local x=salt..password
    if #x>52 then return false end
    local xor,band,ror,shr=bit32.bxor,bit32.band,bit32.rrotate,bit32.rshift
    local k={
      0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
      0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
      0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
      0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
      0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
      0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
      0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
      0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2,
    }
    local init={0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19}
    local a,b,c,d,e,f,g,h=(table.unpack or unpack)(init)
    local w,mod={},4294967296
    x=x..string.char(128)..string.rep(string.char(0),61-#x)..string.char(math.floor(#x/32),#x*8%256)
    for i=1,64 do
      if i<=16 then
        local u,v,m,n=x:byte(i*4-3,i*4)
        w[i]=((u*256+v)*256+m)*256+n
      else
        local p,q=w[i-15],w[i-2]
        w[i]=(w[i-16]+xor(ror(p,7),ror(p,18),shr(p,3))+w[i-7]+xor(ror(q,17),ror(q,19),shr(q,10)))%mod
      end
      local t=h+xor(ror(e,6),ror(e,11),ror(e,25))+xor(g,band(e,xor(f,g)))+k[i]+w[i]
      local u=xor(ror(a,2),ror(a,13),ror(a,22))+xor(band(a,b),band(a,c),band(b,c))
      a,b,c,d,e,f,g,h=(t+u)%mod,a,b,c,(d+t)%mod,e,f,g
    end
    local digest=""
    for i,n in ipairs({a,b,c,d,e,f,g,h}) do
      local v=(init[i]+n)%mod
      digest=digest..string.format("%04x%04x",math.floor(v/65536),v%65536)
    end
    return digest==verifier
  end
  local held,mode,buffer,timeout=false,nil,"",nil
  local function display(note)
    term.setCursorBlink(false)
    term.clear()
    term.setCursorPos(1,1)
    if mode then
      print(mode=="exit" and "Administrator / Exit" or "Administrator / Reboot")
      print("Enter to confirm, Tab to cancel.")
      if note then print(note) end
      term.write("Password  "..string.rep("*",#buffer))
    end
  end
  function admin.event(ev,key)
    if ev=="key_up" and (key==keys.leftCtrl or key==keys.rightCtrl) then
      held=false
      return "handled"
    end
    if ev=="key" and (key==keys.leftCtrl or key==keys.rightCtrl) then
      held=true
      return "handled"
    end
    if ev=="terminate" or (ev=="key" and held and (key==keys.t or key==keys.r)) then
      if not mode then
        mode=ev=="key" and key==keys.r and "reboot" or "exit"
        timeout=os.startTimer(30)
        display()
      end
      return "handled"
    end
    if not mode then return end
    if (ev=="timer" and key==timeout) or (ev=="key" and key==keys.tab) then
      mode,buffer,held=nil,"",false
      display()
    elseif ev=="char" and not held and #buffer<32 then
      buffer=buffer..key
      display()
    elseif ev=="key" and key==keys.backspace then
      buffer=buffer:sub(1,-2)
      display()
    elseif ev=="key" and (key==keys.enter or key==keys.numPadEnter) then
      local ok=matches(buffer)
      buffer=""
      if ok then
        local action=mode
        mode,held=nil,false
        display()
        return action
      end
      display("Incorrect password.")
    elseif ev~="char" and ev~="key" and ev~="paste" then return end
    return "handled"
  end
end

-- Client adapter for the project's casino_leaderboard_v1. Same on-disk
-- outbox as leaderboard_client.lua, serviced by Plinko's single event loop.
local rank={}
do
  local path="/leaderboard_outbox"
  local state
  local function loadQueue()
    if state then return state end
    if not fs.exists(path) and fs.exists(path..".bak") then fs.move(path..".bak",path) end
    if fs.exists(path) then
      local f=assert(fs.open(path,"r"))
      local data=f.readAll()
      f.close()
      local t=textutils.unserialize(data)
      assert(type(t)=="table" and type(t.seq)=="number" and type(t.events)=="table","Bad leaderboard outbox")
      state=t
    else state={seq=0,events={}} end
    return state
  end
  local function saveQueue()
    local f=assert(fs.open(path..".new","w"))
    f.write(textutils.serialize(state))
    f.close()
    if fs.exists(path..".bak") then fs.delete(path..".bak") end
    if fs.exists(path) then fs.move(path,path..".bak") end
    fs.move(path..".new",path)
  end
  local function send(data,protocol)
    if not rednet.isOpen(cfg.bankSide) then return end
    if cfg.leaderboard then rednet.send(cfg.leaderboard,data,protocol)
    else rednet.broadcast(data,protocol) end
  end
  local function record(id,name,balance,bet,payout)
    local q=loadQueue()
    q.seq=q.seq+1
    local entry={id=os.getComputerID()..":"..q.seq,account=id,name=name,balance=balance,
      game=bet and "Plinko" or nil,bet=bet,payout=payout,time=os.epoch("utc")}
    q.events[#q.events+1]=entry
    saveQueue()
    send(entry,"casino_leaderboard_v1")
  end
  local function attempt(fn,...)
    local ok,err=pcall(fn,...)
    if not ok and not rank.warned then
      rank.warned=true
      print("Leaderboard error. Check outbox and modem.")
      print(tostring(err))
    end
  end
  function rank.record(...) attempt(record,...) end
  local function service()
    local q=loadQueue()
    if rank.dirty then saveQueue() rank.dirty=nil end
    for i=1,math.min(10,#q.events) do send(q.events[i],"casino_leaderboard_v1") end
  end
  function rank.tick()
    rank.timer=os.startTimer(2)
    attempt(service)
  end
  function rank.flush()
    if rank.dirty then attempt(saveQueue) end
  end
  function rank.fetch(mode,page)
    rank.serial=(rank.serial or 0)+1
    local token=os.epoch("utc")+rank.serial
    rank.view={mode=mode,page=page,token=token,timeout=os.startTimer(3)}
    attempt(send,{mode=mode,page=page,token=token},"casino_leaderboard_query_v1")
  end
  local function num(v)
    return type(v)=="number" and math.abs(v)<2^53 and v==math.floor(v)
  end
  function rank.receive(sender,msg,protocol)
    if cfg.leaderboard and sender~=cfg.leaderboard then return false end
    if protocol=="casino_leaderboard_ack_v1" and state and type(msg)=="string" then
      for i,e in ipairs(state.events) do
        if e.id==msg then table.remove(state.events,i) rank.dirty=true break end
      end
      return false
    end
    local v=rank.view
    if not v or protocol~="casino_leaderboard_page_v1" or type(msg)~="table"
        or msg.token~=v.token or msg.mode~=v.mode or type(msg.rows)~="table"
        or #msg.rows>5 or not num(msg.page) or not num(msg.pages)
        or msg.page<1 or msg.page>msg.pages then return false end
    for i=1,#msg.rows do
      local row=msg.rows[i]
      if type(row)~="table" or type(row.name)~="string" or not num(row.rank)
        or not num(row.account) or not num(row.net) or not num(row.wins)
        or not num(row.losses) or not num(row.draws) then return false end
    end
    v.page,v.pages,v.rows,v.timeout,v.offline=msg.page,msg.pages,msg.rows,nil,nil
    return true
  end
end

-- Write-ahead record on the computer, never on a card. No PIN in these tables.
-- Keep the previous generation until the new record is closed and verified.
local function prefix(id) return cfg.folder.."/"..tostring(id) end
local function readTable(path)
  local file=assert(fs.open(path,"r"),"Cannot read file: "..path)
  local data=file.readAll()
  file.close()
  local t=textutils.unserialize(data)
  assert(type(t)=="table" and type(t.seq)=="number" and type(t.game)=="table"
    and (t.phase=="wit" or t.phase=="dep" or t.phase=="play" or t.phase=="done"),
    "Damaged journal: "..path)
  return t
end
local function record(id)
  local root=prefix(id)
  local newest
  for i=0,1 do
    local file=root.."."..i
    if fs.exists(file) then
      local entry=readTable(file)
      assert(entry.id==id,"Wrong disk ID in journal")
      if not newest or entry.seq>newest.seq then newest=entry end
    end
  end
  return newest
end
local function save(id,phase,g)
  if not fs.exists(cfg.folder) then fs.makeDir(cfg.folder) end
  local old=record(id)
  local seq=old and old.seq+1 or 1
  local root=prefix(id)
  local file=root.."."..(seq%2)
  local tmp=root..".tmp"
  local raw=textutils.serialize({seq=seq,phase=phase,game=g,id=id})
  local handle=assert(fs.open(tmp,"w"),"Cannot save game")
  handle.write(raw)
  handle.close()
  assert(readTable(tmp).seq==seq,"Journal write error")
  if fs.exists(file) then fs.delete(file) end
  fs.move(tmp,file)
  if phase=="done" then
    local prev=root.."."..((seq+1)%2)
    if fs.exists(prev) then fs.delete(prev) end
    fs.delete(file)
  end
end
local function keep(id,g)
  save(id,(g.pot>0) and "play" or "done",g)
end
local cmd,argId,decision=...
if cmd=="check" or cmd=="pruefen" then
  if decision=="booked" then decision="gebucht" elseif decision=="declined" then decision="abgelehnt" end
  local id=assert(tonumber(argId),"plinko check <disk-id>")
  local entry=record(id)
  if not entry or entry.phase=="done" then print("No pending transaction.") return end
  local g=entry.game
  print("Disk "..id.." / Status "..entry.phase)
  if entry.phase=="play" then print("Resume with the card and PIN.") return end
  print((entry.phase=="wit" and "Bet $" or "Win $")..
        (entry.phase=="wit" and cost(g) or g.pot))
  if decision~="gebucht" and decision~="abgelehnt" then
    print("Check the bank log first!")
    print("Then run plinko check "..id.." booked")
    print("or plinko check "..id.." declined")
    return
  end
  if (entry.phase=="wit")==(decision=="gebucht") then keep(id,g)
  else save(id,"done",g) end
  if decision=="gebucht" and (entry.phase=="dep" or (g.pot==0)) then
    rank.record(id,nil,nil,cost(g),entry.phase=="dep" and g.pot or 0)
  end
  print("Journal updated locally. No bank request sent.")
  return
end

local mon,left,wire,drive,speaker,dx,dy
local frame,buttons,oldRows,cache={}, {}, {}, {}
local function put(x,y,text)
  local row=frame[y]
  if not row or x>=W or x+#text<=0 then return end
  if x<0 then text=sub(text,1-x) x=0 end
  if x+#text>W then text=sub(text,1,W-x) end
  frame[y]=sub(row,1,x)..text..sub(row,x+#text+1)
end
local function box(x,y,w,h,c)
  local s=rep(c,w)
  for j=y,y+h-1 do put(x,j,s) end
end
local function stroke(x1,y1,x2,y2,c)
  local n=max(1,abs(x2-x1),abs(y2-y1))
  for i=0,n do
    put(floor(x1+(x2-x1)*i/n+.5),floor(y1+(y2-y1)*i/n+.5),c)
  end
end
local function rim(x,y,w,h,c)
  box(x+1,y,w-2,1,c) box(x+1,y+h-1,w-2,1,c)
  box(x,y+1,1,h-2,c) box(x+w-1,y+1,1,h-2,c)
end
-- Original five-pixel lettering, with wider shapes where needed.
local glyph={
  A="25755",B="65656",C="34443",D="65556",E="74647",F="74644",G="34553",
  H="55755",I="72227",J="71152",K="55655",L="44447",M="9f999",N="9db99",
  O="25552",P="65644",Q="699b7",R="65655",S="34216",T="72222",U="55557",
  V="55552",W="999f9",X="55255",Y="55222",Z="71247",
  ["0"]="75557",["1"]="26227",["2"]="71747",["3"]="71717",["4"]="55711",
  ["5"]="74717",["6"]="74757",["7"]="71122",["8"]="75757",["9"]="75717",
  [" "]="00000",["-"]="00700",["+"]="02720",["."]="00002",[","]="00024",
  [":"]="02020",["/"]="11244",["!"]="22202",["?"]="61202",["<"]="12421",
  [">"]="42124",["%"]="951a9",["$"]="37656",["="]="07070",["#"]="5f5f5",
}
local font={}
for letter,rows in pairs(glyph) do
  local w=rows:find("[89a-f]") and 4 or 3
  local map={w=w}
  for y=1,5 do
    local n=tonumber(sub(rows,y,y),16)
    local pixels=""
    for j=w-1,0,-1 do pixels=pixels..(floor(n/(2^j))%2==1 and "#" or " ") end
    map[y]=pixels
  end
  font[letter]=map
end
local function width(text,s)
  local n=-1
  for i=1,#text do n=n+(font[sub(text,i,i)] or font["?"]).w+1 end
  return n*(s or 1)
end
local function label(cx,y,text,c,s)
  s=s or 1
  text=tostring(text)
  local x=cx-floor(width(text,s)/2)
  for i=1,#text do
    local ch=font[sub(text,i,i)] or font["?"]
    for row=1,5 do
      for a,run in ch[row]:gmatch("()(#+)") do
        box(x+(a-1)*s,y+(row-1)*s,#run*s,s,c)
      end
    end
    x=x+(ch.w+1)*s
  end
end

-- Seven-row face for labels at a distance. Each row is a five-bit mask.
local large={
 A={14,17,17,31,17,17,17},B={30,17,17,30,17,17,30},C={15,16,16,16,16,16,15},
 D={30,17,17,17,17,17,30},E={31,16,16,30,16,16,31},F={31,16,16,30,16,16,16},
 G={15,16,16,23,17,17,15},H={17,17,17,31,17,17,17},I={14,4,4,4,4,4,14},
 J={7,2,2,2,2,18,12},K={17,18,20,24,20,18,17},L={16,16,16,16,16,16,31},
 M={17,27,21,21,17,17,17},N={17,25,25,21,19,19,17},O={14,17,17,17,17,17,14},
 P={30,17,17,30,16,16,16},Q={14,17,17,17,21,18,13},R={30,17,17,30,20,18,17},
 S={15,16,16,14,1,1,30},T={31,4,4,4,4,4,4},U={17,17,17,17,17,17,14},
 V={17,17,17,17,17,10,4},W={17,17,17,21,21,21,10},X={17,17,10,4,10,17,17},
 Y={17,17,10,4,4,4,4},Z={31,1,2,4,8,16,31},
 ["0"]={14,17,17,17,17,17,14},["1"]={4,12,4,4,4,4,14},["2"]={14,17,1,2,4,8,31},
 ["3"]={30,1,1,14,1,1,30},["4"]={2,6,10,18,31,2,2},["5"]={31,16,16,30,1,1,30},
 ["6"]={14,16,16,30,17,17,14},["7"]={31,1,2,4,8,8,8},["8"]={14,17,17,14,17,17,14},
 ["9"]={14,17,17,15,1,1,14},["-"]={0,0,0,31,0,0,0},["+"]={0,4,4,31,4,4,0},
 ["/"]={1,1,2,4,8,16,16},["="]={0,0,31,0,31,0,0},["%"]={17,1,2,4,8,16,17},["$"]={4,15,20,14,5,30,4}
}
large["."]={0,0,0,0,0,0,4}
large["<"]={1,2,4,8,4,2,1}
large[">"]={16,8,4,2,4,8,16}
large["%"]={25,25,2,4,8,19,19}
-- Numeric face for the header, stake and ladder. One mask per 7-pixel row.
local digits={
  ["0"]={62,99,99,99,99,99,99,99,62},
  ["1"]={12,28,60,12,12,12,12,12,63},
  ["2"]={62,99,3,7,14,28,56,112,127},
  ["3"]={126,3,3,6,30,6,3,3,126},
  ["4"]={6,14,30,54,102,102,127,6,6},
  ["5"]={127,96,96,96,126,3,3,3,126},
  ["6"]={30,48,96,96,126,99,99,99,62},
  ["7"]={127,3,6,6,12,12,24,24,24},
  ["8"]={62,99,99,99,62,99,99,99,62},
  ["9"]={62,99,99,99,63,3,3,6,60},
  ["$"]={8,62,104,104,62,11,11,62,8}
}
-- High-contrast faces. Expand outside strokes and preserve the counters of
-- letters and digits, even where a regular 2x enlargement does not fit.
local faces={
  {{4,3,2,1,0},{1,2,3,4,5,6,7},1},
  {{4,4,3,2,1,0,0},{1,2,2,3,4,5,6,6,7},1},
  {{4,4,3,3,2,2,1,1,0,0},{1,1,2,2,3,3,4,4,5,5,6,6,7,7},2},
}
local function wide(cx,y,t,c,limit,size)
  t=tostring(t)
  size=size or 1
  local original=#faces[size][2]
  while size>1 and #t*(#faces[size][1]+faces[size][3])-faces[size][3]>limit do size=size-1 end
  local cols,rows,gap=faces[size][1],faces[size][2],faces[size][3]
  local extent=#t*(#cols+gap)-gap
  if extent>limit then label(cx,y+floor((original-5)/2),t,c) return end
  local x=cx-floor(extent/2)
  y=y+floor((original-#rows)/2)
  for i=1,#t do
    local ch=sub(t,i,i)
    local number=size==2 and digits[ch]
    local gl=large[ch]
    if number then
      for j,bits in ipairs(number) do
        for k=6,0,-1 do
          if bits%2==1 then put(x+k,y+j-1,c) end
          bits=floor(bits/2)
        end
      end
    elseif gl then
      for j,row in ipairs(rows) do
        local bits=gl[row]
        for u,bit in ipairs(cols) do
          if floor(bits/2^bit)%2==1 then put(x+u-1,y+j-1,c) end
        end
      end
    end
    x=x+#cols+gap
  end
end
-- Choose the best two colours for every 2 x 3 character, then encode the
-- upper five bits as a CC mosaic. The bottom-right pixel sets the background.
local distance={}
for i,a in ipairs(palette) do
  local d={}
  for j,b in ipairs(palette) do
    local dr,dg,db=floor(a/65536)-floor(b/65536),floor(a/256)%256-floor(b/256)%256,a%256-b%256
    d[string.format("%x",j-1)]=dr*dr*3+dg*dg*4+db*db*2
  end
  distance[string.format("%x",i-1)]=d
end
local function encode(key)
  local seen,chars,pixels={},{},{}
  for i=1,6 do
    local c=sub(key,i,i)
    pixels[i]=c
    if not seen[c] then seen[c]=true chars[#chars+1]=c end
  end
  local bg,fg=pixels[6],chars[1]
  if #chars>2 then
    local best=math.huge
    for a=1,#chars-1 do
      for b=a+1,#chars do
        local da,db=distance[chars[a]],distance[chars[b]]
        local score=0
        for i=1,6 do
          local t=pixels[i]
          score=score+min(da[t],db[t])
        end
        if score<best then best=score fg,bg=chars[a],chars[b] end
      end
    end
    for i=1,6 do
      local t=pixels[i]
      pixels[i]=distance[fg][t]<distance[bg][t] and fg or bg
    end
    if pixels[6]==fg then fg,bg=bg,fg end
  elseif fg==bg then fg=chars[2] or bg end
  local code=0
  for i=5,1,-1 do code=code*2+(pixels[i]~=bg and 1 or 0) end
  local entry={code==0 and " " or string.char(128+code),fg,bg}
  cache[key]=entry
  return entry
end
-- Text on a 6x9 native glyph grid can share a row with pixel artwork.
-- x and y are zero-based graphic coordinates. Snap to whole characters.
local native={}
local function caption(cx,y,t,fg,bg)
  local left=floor((cx-#t)/2)
  local row=floor(y/3)*3
  assert(left>=0 and left+#t<=W/2 and row>=0 and row<H,"Caption outside monitor: "..t)
  local parts=native[row] or {}
  parts[#parts+1]={left,t,fg or "0",bg or "f"}
  native[row]=parts
end
local function replace(line,left,span)
  return sub(line,1,left)..span..sub(line,left+#span+1)
end
local function flush()
  for y=0,H-1,3 do
    local old=oldRows[y]
    local a,b,c=frame[y],frame[y+1],frame[y+2]
    if not old or a~=old.a or b~=old.b or c~=old.c or native[y] or old.native then
      local text,fg,bg={},{},{}
      for x=1,W,2 do
        local k=sub(a,x,x+1)..sub(b,x,x+1)..sub(c,x,x+1)
        local m=cache[k] or encode(k)
        local n=(x+1)/2
        text[n],fg[n],bg[n]=m[1],m[2],m[3]
      end
      text,fg,bg=concat(text),concat(fg),concat(bg)
      if native[y] then
        for _,p in ipairs(native[y]) do
          text=replace(text,p[1],p[2])
          fg=replace(fg,p[1],rep(p[3],#p[2]))
          bg=replace(bg,p[1],rep(p[4],#p[2]))
        end
      end
      local lo,hi=1,W/2
      if old then
        local function same(i)
          return string.byte(text,i)==string.byte(old[1],i)
            and string.byte(fg,i)==string.byte(old[2],i)
            and string.byte(bg,i)==string.byte(old[3],i)
        end
        while lo<=hi and same(lo) do lo=lo+1 end
        while hi>=lo and same(hi) do hi=hi-1 end
      end
      if hi>=lo then
        mon.setCursorPos(dx+lo,dy+1+y/3)
        mon.blit(sub(text,lo,hi),sub(fg,lo,hi),sub(bg,lo,hi))
      end
      oldRows[y]={text,fg,bg,a=a,b=b,c=c,native=native[y]~=nil}
    end
  end
end
local function touch(x,y,w,h,action)
  if action then buttons[#buttons+1]={x=x,y=y,w=w,h=h,action=action} end
end
-- Outline, surface, top highlight, ink, low bevel.
local styles={
  blue={"6","c","7","0","b"}, plum={"5","d","4","0","b"},
  gold={"1","2","0","f","3"}, red={"4","3","1","f","d"},
  dark={"c","e","b","6","f"}, ice={"7","7","0","f","a"},
  green={"8","9","8","f","a"}, lime={"9","8","0","f","9"},
}
local function button(x,y,w,h,title,style,action,size)
  local z=styles[style or "blue"]
  box(x+1,y+1,w-2,h-2,z[2])
  rim(x,y,w,h,z[1])
  box(x+3,y,w-6,1,z[3])
  box(x+1,y+h-2,w-2,1,z[5])
  if title~="" then
    local face=size or (h>=16 and 2 or 1)
    wide(x+floor(w/2),y+floor((h-#faces[face][2])/2),title,z[4],w-4,face)
  end
  touch(x,y,w,h,action)
end
local function panel(x,y,w,h,c)
  box(x,y,w,h,"f")
  rim(x,y,w,h,c or "b")
  put(x+2,y,"777") put(x+w-5,y+h-1,"555")
end

-- Notes are timed independently of the ball, so removal and bank events
-- continue to be processed during jingles.
local function note(instrument,pitch,volume)
  if muted or not speaker or not wire then return end
  pcall(wire.callRemote,speaker,"playNote",instrument,volume or cfg.volume,pitch)
end
local function melody(notes,kind)
  tune={notes=notes,pos=1,kind=kind or "harp"}
  note(tune.kind,notes[1])
  noteTimer=os.startTimer(.14)
end
local function nextNote()
  tune.pos=tune.pos+1
  local key=tune.notes[tune.pos]
  if key then note(tune.kind,key) noteTimer=os.startTimer(.14)
  else noteTimer,tune=nil,nil end
end
local function terminal(msg)
  print("[Plinko] "..msg)
end
local function configure()
  problem=nil
  local radio=peripheral.getType(cfg.bankSide)=="modem" and peripheral.wrap(cfg.bankSide)
  left=radio and radio.isWireless and radio.isWireless()
  wire=peripheral.getType(cfg.wire)=="modem" and peripheral.wrap(cfg.wire) or nil
  mon=peripheral.getType(cfg.monitor)=="monitor" and peripheral.wrap(cfg.monitor) or nil
  speaker,drive=nil,nil
  if not mon or not mon.isColor() then
    mon=nil problem="NEED ADVANCED MONITOR ON TOP"
  else
    if mon.getTextScale()~=.5 then mon.setTextScale(.5) end
    local w,h=mon.getSize()
    dx,dy=floor((w-W/2)/2),floor((h-H/3)/2)
    if dx<0 or dy<0 then
      mon.setBackgroundColor(32768) mon.clear() mon.setCursorPos(1,1)
      mon.write("3 x 3 Advanced Monitor")
      problem="MONITOR TOO SMALL  "..w.." X "..h
      mon=nil
    else
      for i,color in ipairs(palette) do
        mon.setPaletteColor(2^(i-1),floor(color/65536)/255,floor(color/256)%256/255,color%256/255)
      end
      mon.setCursorBlink(false)
      mon.setBackgroundColor(32768) mon.clear()
      oldRows={}
    end
  end
  if not wire or not wire.getNamesRemote then problem=problem or "CONNECT WIRED MODEM ON RIGHT"
  else
    local devices=wire.getNamesRemote()
    table.sort(devices)
    for _,name in ipairs(devices) do
      local kind=wire.getTypeRemote(name)
      if kind=="drive" and (not cfg.drive or cfg.drive==name) then
        if drive then problem=problem or "SELECT DRIVE IN CONFIG" else drive=name end
      elseif kind=="speaker" and (not cfg.speaker or cfg.speaker==name) then
        speaker=speaker or name
      end
    end
    if not drive then problem=problem or "DRIVE NOT FOUND" end
  end
  if not left then problem=problem or "NEED WIRELESS MODEM ON LEFT"
  elseif not rednet.isOpen(cfg.bankSide) then rednet.open(cfg.bankSide) end
  if problem then terminal(problem)
  else terminal("top  /  "..drive.."  /  "..(speaker or "Sound off").."  /  Bank "..cfg.bank) end
end
local function diskId()
  if not drive or not wire or problem then return nil end
  local ok,id=pcall(wire.callRemote,drive,"getDiskID")
  if ok and type(id)=="number" and id>=0 and id==floor(id) then return id end
end
local function reset(id,msg)
  session=session+1
  rank.view=nil
  S={id=id,pin="",msg=msg or ""}
  actionTimer,noteTimer,tune=nil,nil,nil
end
local function sync(force)
  local id=diskId()
  local invalid=false
  if not id and drive and not problem then
    local ok,present=pcall(wire.callRemote,drive,"isDiskPresent")
    invalid=ok and present==true
  end
  if force or S.id~=id or invalid~=(S.invalid or false) then
    reset(id,invalid and "BANK DISK REQUIRED" or "")
    S.invalid=invalid
    if id then
      local ok,label=pcall(wire.callRemote,drive,"getDiskLabel")
      if ok and type(label)=="string" then S.name=label:sub(1,100) end
      local entry=record(id)
      if entry and (entry.phase=="wit" or entry.phase=="dep") and not request then
        S.msg="PENDING PAYMENT"
        terminal("Check the bank log. Disk "..id..", "..entry.phase)
      end
      note("harp",14)
    end
    return true
  end
  return false
end
local function beginBank(kind,value,g)
  if request or blocked or not S.id or sync(false) then return end
  if kind=="wit" and (value>cfg.maxBet or value~=cost(g)) then
    stopAuto() S.msg="MAX BET $"..cfg.maxBet
    return
  end
  -- rednet.send uses every open modem. Never leak a PIN to the wired bus.
  if not rednet.isOpen(cfg.bankSide) then stopAuto() S.msg="CHECK BANK MODEM" return end
  for _,side in ipairs(peripheral.getNames()) do
    if side~=cfg.bankSide and rednet.isOpen(side) then
      stopAuto()
      S.msg="LEFT REDNET ONLY"
      terminal("Another Rednet modem is open: "..side)
      return
    end
  end
  local msg
  if kind=="bal" then msg={"bal",S.id,cfg.atm,S.pin}
  else
    assert(value>0 and value==floor(value) and g)
    save(S.id,kind,g)
    msg={kind,S.id,value,cfg.atm,S.pin}
  end
  request={kind=kind,id=S.id,name=S.name,session=session,game=g,timeout=os.startTimer(cfg.timeout)}
  S.msg=""
  local ok,sent=pcall(rednet.send,cfg.bank,msg,cfg.protocol)
  if not ok or not sent then
    blocked="CHECK BANK CONNECTION"
    terminal("Send failed. Disk "..S.id.." / "..kind..". Check bank status.")
    reset(nil)
  end
end

-- Hand-drawn arcade lettering. Outline and bevels follow the same mask.
local art={}
do
  local letters={
    {"1111110","1100011","1100011","1100011","1111110","1100000","1100000","1100000","1100000"},
    {"1100000","1100000","1100000","1100000","1100000","1100000","1100000","1100000","1111111"},
    {"1111","0110","0110","0110","0110","0110","0110","0110","1111"},
    {"1100011","1100011","1110011","1111011","1101111","1101111","1100111","1100011","1100011"},
    {"1100011","1100110","1101100","1111000","1111000","1101100","1100110","1100011","1100011"},
    {"0111110","1100011","1100011","1100011","1100011","1100011","1100011","1100011","0111110"}
  }
  function art.logo(cx,y,s)
    local strip="007776655"
    for layer=(s==1 and 1 or 2),0,-1 do
      local x=cx-(s==1 and 25 or 23*s)
      for _,glyphs in ipairs(letters) do
        for i,row in ipairs(glyphs) do
          for start,run in row:gmatch("()(1+)") do
            local color=layer==2 and "d" or layer==1 and (s==1 and "b" or "4") or sub(strip,i,i)
            box(x+(start-1)*s+floor((9-i)*s/4),y+(i-1)*s+layer*s,#run*s,s,color)
          end
        end
        x=x+(#glyphs[1]+(s==1 and 2 or 1))*s
      end
    end
  end
  local function disc(x,y,r,color)
    for j=-r,r do
      local k=round(math.sqrt(r*r-j*j))
      put(x-k,y+j,rep(color,2*k+1))
    end
  end
  local function star(x,y,c)
    put(x-1,y,c..c..c) put(x,y-1,c) put(x,y+1,c)
  end
  -- Two scales of the same neon harbour. Cache only the static silhouettes.
  local sky,lights={},{}
  local function skyline(menu)
    local id=menu and 1 or 2
    local horizon=menu and 78 or 62
    local top=menu and 0 or 15
    local sunX,sunY,r=menu and 83 or 96,menu and 52 or 45,menu and 21 or 12
    local windows={}
    local seed=177
    local function rand(n) seed=seed*16807%2147483647 return seed%n end
    for _,band in ipairs({{top,"f"},{horizon-35,"e"},{horizon-23,"c"},{horizon-14,"b"},{horizon-8,"d"}}) do
      box(0,band[1],W,horizon-band[1],band[2])
      if band[1]>top then
        for j=1,16 do put(rand(W),band[1]+rand(3)-2,rep(band[2],rand(7)+1)) end
      end
    end
    disc(sunX,sunY,r+2,"d")
    for j=-r,r do
      local span=round(math.sqrt(r*r-j*j))
      local col=j<-.45*r and "1" or j<0 and "2" or j<.45*r and "3" or "4"
      if j>=0 and j%4==0 or j>r*.5 and j%4==1 then col="d" end
      put(sunX-span,sunY+j,rep(col,2*span+1))
    end
    for i=1,12 do
      local x=rand(W)
      local y=horizon-rand(9)-5
      for k=-12,12 do box(x+k,y+abs(k),1,horizon-y,"c") end
    end
    for layer=1,2 do
      local x=0
      while x<W do
        local w=rand(6)+3
        local y=horizon-3-rand(menu and 17 or 11)-(layer==1 and 4 or 0)
        if not menu and x<24 then y=y-6 end
        local c=layer==1 and "e" or "f"
        box(x,y,w,horizon-y+1,c)
        if w>=6 then
          box(x+1,y-2,w-3,2,c) box(x+2,y-5,1,4,c)
          put(x+2,y-5,"4")
        end
        for i=1,w-1,2 do
          for j=y+1,horizon-1,3 do
            if rand(4)>0 then
              local color=({"b","6","a","d","5"})[rand(5)+1]
              put(x+i,j,color)
              if rand(5)==1 then windows[#windows+1]={x+i,j} end
            end
          end
        end
        x=x+w+rand(2)
      end
    end
    box(0,horizon,W,H-horizon,"f")
    box(0,horizon,W,1,"5")
    for i=-12,12 do stroke(57+i*6,horizon+1,57+i*27,horizon+30,"c") end
    for _,dy in ipairs({2,5,10,17,26,37}) do box(0,horizon+dy,W,1,"b") end
    local rows={}
    for y=top,H-1 do rows[y]=frame[y] end
    lights[id],sky[id]=windows,rows
  end
  function art.sky(menu)
    local id=menu and 1 or 2
    if not sky[id] then skyline(menu) end
    local t=scene.tick
    for y=menu and 0 or 15,H-1 do frame[y]=sky[id][y] end
    for i,window in ipairs(lights[id]) do
      if (t+i*7)%23<4 then put(window[1],window[2],i%3==0 and "1" or "7") end
    end
    for i=1,31 do
      local u,v=(i*47+7)%113,(i*i*11+i*7)%(menu and 43 or 22)+(menu and 1 or 16)
      local a=(t+i*11)%24
      if a<2 then star(u,v,"7") else put(u,v,a<7 and "6" or "c") end
    end
    local age=t%48
    if age<18 then
      for i=0,6 do
        local x=88-4*age+2*i
        local y=(menu and 4 or 16)+age-floor(i/2)
        if y>=(menu and 0 or 15) then put(x,y,sub("07766bc",i+1,i+1)) end
      end
    end
    for j=1,3 do
      local x=(t*(j+1)+38*j)%128-14
      put(x,(menu and 78 or 62)+j*2,"c6677a")
    end
  end
  local function ball(x,y,small)
    if small then
      put(x-1,y-1,"111") put(x-1,y,"012") put(x-1,y+1,"223")
    else
      put(x-1,y-2,"111") put(x-2,y-1,"10112") put(x-2,y,"11122")
      put(x-2,y+1,"22223") put(x-1,y+2,"333")
    end
  end
  function art.demo()
    local t=scene.tick%24
    local path={0,1,0,-1,0,1,2,1}
    for i=0,6 do
      for j=0,i do
        local x,y=36+(j*2-i)*4,36+i*6
        box(x,y,2,2,path[i+1]==j*2-i and i<=t/3 and "1" or "7")
      end
    end
    local row=min(6,floor(t/3))
    local d=(t%3)/3
    if t<21 then ball(36+round((path[row+1]*(1-d)+path[row+2]*d)*4),33+row*6+round(6*d*d)) end
    for i=0,7 do
      local x=6+8*i
      box(x,76,6,3,i==4 and t>=21 and "0" or sub("43211234",i+1,i+1))
    end
  end
  function art.sound()
    local on=not muted and speaker
    local c=on and "7" or "6"
    box(101,6,3,4,c)
    for i=0,2 do box(104+i,5-i,1,6+2*i,c) end
    if on then
      put(108,5,"7") box(109,6,1,4,"7") put(108,10,"7")
      box(111,4,1,2,"a") box(112,6,1,4,"a") box(111,10,1,2,"a")
    else
      stroke(108,6,112,10,"4") stroke(108,10,112,6,"4")
    end
    if speaker then touch(100,0,14,15,"sound") end
  end
  -- Row zero is the first peg. The last point is the centre of a pocket.
  function art.point(n,row,rights)
    local pitch=20-n
    local cx=n==10 and 57 or 56
    local y=row==n and 70 or round(24+42*row/(n-1))
    return cx+(2*rights-row)*pitch/2,y
  end
  local function contact(g,row)
    local x,y=art.point(g.rows,row,g.path[row+1])
    return x,y-(row==g.rows and 0 or g.rows==8 and 3 or 2)
  end
  -- Five ticks per collision. A short upward impulse, then increasing
  -- downward velocity. Both endpoints are derived from the recorded path.
  function art.position(g,tick)
    if tick<5 then
      local x,y=contact(g,0)
      return x,round(17+(y-17)*(tick/5)^2)
    end
    local row=floor(tick/5)-1
    if row>=g.rows then return contact(g,g.rows) end
    local a,b=contact(g,row)
    local x,y=contact(g,row+1)
    local d=tick%5/5
    return round(a+(x-a)*d),round(b+(y-b)*d*d-5*d*(1-d))
  end
  local function peg(x,y,c,hit)
    if hit then
      put(x-2,y,"21112") put(x,y-1,"1") put(x,y+2,"2")
    else
      put(x-1,y,c=="b" and "bb" or c=="1" and "11" or "00") put(x-1,y+1,c..c)
    end
  end
  function art.board(g)
    local n,t=g.rows,S.tick
    local count=t and min(n,floor(t/5)) or (S.landed and n or 0)
    local edge=20-n
    local center=n==10 and 57 or 56
    for y=16,71 do
      local half=round(edge+3+max(0,y-24)*(n-1)*edge/84)
      box(center-half,y,2*half,1,"f")
      for _,x in ipairs({center-half,center+half-1}) do
        local phase=(scene.tick*2-y)%24
        put(x,y,phase<3 and "7" or phase<7 and "5" or "b")
      end
    end
    for i=1,count do
      local x,y=art.point(n,i-1,g.path[i])
      local u,v=art.point(n,i,g.path[i+1])
      if i<count or S.landed then stroke(x,y,u,v,"d") end
    end
    for i=0,n-1 do
      for j=-1,i+1 do
        local x,y=art.point(n,i,j)
        local lit=i<count and g.path[i+1]==j
        local c=lit and "1" or (j==-1 or j>i) and "b" or "7"
        peg(x,y,c,lit and t and i+1==count and t%5<3)
      end
    end
    if t then
      for k=4,1,-1 do
        if t>=k then
          local x,y=art.position(g,t-k)
          put(x,y,sub("234d",k,k))
        end
      end
      local x,y=art.position(g,t)
      ball(x,y,n>8)
    elseif S.landed then
      local x=art.point(n,n,g.bin)
      put(x-2,68,"11111") put(x-1,69,"111") put(x,70,"0")
    else ball(center,18,n>8) end
  end
end

local function cash(n)
  return "$"..string.format("%.0f",n)
end
local function headline(title)
  box(0,0,W,15,"e")
  wide(57,3,title,"0",110,2)
  put(0,14,rep("b",W)) put(46,14,rep("7",22))
end
local function welcome()
  art.sky(true)
  art.logo(57,6,2)
  if blocked or problem or (request and not S.id) then
    panel(2,42,110,23,"4")
    wide(57,45,blocked and "BANK" or problem and "SETUP" or "BANK","1",100)
    caption(57,57,blocked or problem or "WAITING FOR REPLY","0")
    return
  end
  if not S.id then
    art.demo()
    box(0,81,W,15,"f")
    wide(57,84,S.invalid and "BANK DISK ONLY" or "INSERT DISK",scene.tick%6<3 and "1" or "0",110,2)
    button(1,97,77,16,"LEADERBOARD","blue","ranks")
    button(80,97,33,16,"INFO","plum","info")
    return
  end
  panel(15,30,84,83,"6")
  local msg=request and "CHECKING" or S.msg~="" and S.msg or "ENTER PIN"
  wide(57,33,msg,S.msg~="" and "3" or "0",79)
  for i=1,cfg.pinDigits do
    local x=57+(i-3)*11
    box(x-3,43,7,5,i<=#S.pin and "7" or "c")
  end
  local pad={"1","2","3","4","5","6","7","8","9","<","0","OK"}
  for i,v in ipairs(pad) do
    local x,y=19+(i-1)%3*26,51+floor((i-1)/3)*15
    local color=v=="OK" and "green" or v=="<" and "plum" or "blue"
    button(x,y,24,13,v,request and "dark" or color,v)
  end
end
local function binColor(g,k)
  local i=min(k,g.rows-k)
  local colors={[8]="43221",[10]="443221",[12]="4433221"}
  return sub(colors[g.rows],i+1,i+1)
end
local function bins(g)
  local width=20-g.rows
  for i=0,g.rows do
    local cx=art.point(g.rows,g.rows,i)
    local x=cx-width/2
    local lit=S.landed and g.bin==i
    local c=lit and "8" or binColor(g,i)
    local txt=factor(rateAt(g,i))
    -- Reserve a dark channel even between two four-character payouts.
    -- On the denser boards display the factor without the trailing x.
    if g.rows==12 or #txt>=width/2 then txt=sub(txt,1,-2) end
    box(x,72,width-1,8,c)
    box(x+1,72,width-3,1,lit and "0" or "1")
    box(x,79,width-1,1,lit and "9" or "d")
    caption(cx,75,txt,"f",c)
    if lit then box(x,72,width,1,"0") end
  end
  if g.rows==12 then
    caption(2,75,"x","0")
    caption(112,75,"x","0")
  end
end
local function stat(cx,heading,value,color,limit)
  caption(cx,84,heading,"7","e")
  wide(cx,88,value,color,limit)
end
local function playPage()
  local g=S.game
  local busy=request or S.tick or S.auto
  local ready=not busy and g.pot==0
  art.sky(false)
  art.board(g)
  art.logo(26,2,1)
  caption(75,0,"BALANCE","6")
  local balance=cash(floor(S.balance))
  if #balance>12 then caption(75,6,balance,"8")
  else wide(75,4,balance,"8",49,2) end
  art.sound()
  box(0,14,114,1,"c")
  box(0,15,114,1,"f")
  panel(0,16,40,16,"b")
  local value=S.last and S.last.pot or payout(cost(g),rateAt(g,0))
  local heading=S.last and "LAST PAY" or "TOP PAY"
  caption(20,18,value>=100000 and heading.." ($)" or heading,"6")
  wide(20,22,value>=100000 and tostring(value) or cash(value),"1",36)
  button(78,17,35,13,"RANKS",ready and "blue" or "dark",ready and "ranks" or nil)
  if S.last and not S.tick then
    local text=factor(S.last.rate)
    box(4,33,32,5,"e")
    caption(20,33,text.."  "..string.format("%+d",S.last.pot-S.last.bet),S.last.pot>=S.last.bet and "8" or "3","e")
  end
  bins(g)
  box(0,81,W,16,"e")
  button(0,82,11,14,"-",ready and g.stake>1 and "blue" or "dark","less")
  button(41,82,11,14,"+",ready and g.stake<#cfg.stakes and "blue" or "dark","more")
  stat(26,"BET",cash(cost(g)),"0",29)
  box(53,83,1,12,"c") box(88,83,1,12,"c")
  stat(70,"RISK",modes[g.risk],({"8","1","4"})[g.risk],26)
  stat(99,"ROWS",tostring(g.rows),"0",16)
  if ready then
    label(84,89,">","6") label(110,89,">","6")
    touch(54,81,34,16,"risk") touch(89,81,25,16,"rows")
  end
  button(0,98,29,16,"INFO",ready and "blue" or "dark","info",1)
  local title,style,action="START",scene.tick%6<3 and "lime" or "green","start"
  if request then title,style,action=request.kind=="dep" and "PAYING" or "WAIT","dark",nil
  elseif S.tick then title,style,action="DROP","dark",nil
  elseif g.pot>0 then title,style,action="COLLECT","gold","collect"
  elseif S.auto then title,style,action="AUTO","dark",nil end
  button(31,98,50,16,title,style,action)
  button(83,98,31,16,S.auto and "STOP" or "AUTO",S.auto and "red" or ready and "plum" or "dark",S.auto and "stop" or "auto",1)
  if S.msg~="" then
    panel(8,38,98,15,"4")
    wide(57,42,S.msg,"0",94)
  end
end
local function helpPage()
  local g=S.game or fresh()
  local info=S.help==1
  headline(info and "HOW TO PLAY" or "PAYOUTS")
  if info then
    local sections={
      {"1  CHOOSE YOUR BET","Use - or + to set the stake for one ball."},
      {"2  RISK AND ROWS","Tap either setting to change the board."},
      {"3  PRESS START","Each peg sends the ball left or right, 50/50."},
      {"4  PAYOUT","Bet x pocket value. Below 1x returns less than bet."},
      {"5  AUTO / STOP","AUTO repeats your bet. STOP ends after this ball."},
    }
    for i,section in ipairs(sections) do
      local y=18+(i-1)*15
      wide(57,y,section[1],"7",108)
      caption(57,y+9,section[2],"0")
    end
  else
    caption(57,18,g.rows.." ROWS     "..modes[g.risk].." RISK     BET "..cash(cost(g)),"1")
    box(0,24,114,6,"c")
    caption(15,24,"POCKET","0","c") caption(42,24,"MULT","0","c")
    caption(68,24,"PAYOUT","0","c") caption(96,24,"ODDS / BIN","0","c")
    local paths=1
    for i=0,g.rows/2 do
      local row=30+9*i
      local bg=i%2==0 and "e" or "f"
      local f=rateAt(g,i)
      local index=i==g.rows/2 and tostring(i+1) or (i+1).." / "..(1+g.rows-i)
      box(0,row,114,9,bg)
      caption(15,row+3,index,"0",bg)
      caption(42,row+3,factor(f),binColor(g,i),bg)
      caption(68,row+3,cash(payout(cost(g),f)),"8",bg)
      caption(96,row+3,string.format("%.3f%%",paths*100/2^g.rows),"0",bg)
      paths=paths*(g.rows-i)/(i+1)
    end
    caption(57,93,"Left to right. Odds are for one pocket.","6")
  end
  button(0,99,29,15,"BACK","blue","back")
  button(31,99,46,15,info and "PAYOUTS" or "RULES","plum","page")
  button(79,99,35,15,"RANKS","blue","ranks")
end
local function rankPage()
  local v=rank.view
  headline("LEADERBOARD")
  button(3,17,53,13,"CASINO",v.mode=="casino" and "ice" or "blue","casino")
  button(58,17,53,13,"PLINKO",v.mode=="plinko" and "ice" or "blue","plinko")
  if not v.rows then
    wide(57,49,v.offline and "OFFLINE" or "LOADING","1",100,2)
    if v.offline then button(29,66,56,16,"RETRY","blue","retry") end
  else
    caption(20,33,"#    PLAYER","6") caption(65,33,"W    L    D","6")
    caption(97,33,"NET","6")
    for i,row in ipairs(v.rows) do
      local y=39+(i-1)*10
      local bg=i%2==1 and "e" or "f"
      box(0,y,W,9,bg)
      caption(6,y+3,sub(tostring(row.rank),1,5),row.rank==1 and "1" or "7",bg)
      local name=sub(row.name:gsub("[^ -~]","?"),1,13)
      caption(28,y+1,name,"0",bg)
      caption(28,y+5,"#"..sub(tostring(row.account),1,14),"6",bg)
      for j,n in ipairs({row.wins,row.losses,row.draws}) do
        caption(45+10*j,y+3,n>=10000 and "9k+" or tostring(n),"0",bg)
      end
      local net=string.format("%+.0f",row.net)
      if #net>15 then net=string.format("%+.4g",row.net) end
      caption(97,y+3,net,row.net>=0 and "8" or "3",bg)
    end
    if #v.rows==0 then wide(57,56,"NO RESULTS YET","0",110) end
    caption(57,90,"Page "..v.page.." / "..v.pages,"7")
  end
  local prev=v.rows and v.page>1
  local nextPage=v.rows and v.page<v.pages
  button(1,98,34,16,"PREV",prev and "blue" or "dark",prev and "prev" or nil)
  button(37,98,40,16,"BACK","plum","closeRanks")
  button(79,98,34,16,"NEXT",nextPage and "blue" or "dark",nextPage and "next" or nil)
end
local function draw()
  if not mon then return end
  buttons,native={},{}
  local blank=rep("f",W)
  for y=0,H-1 do frame[y]=blank end
  if problem or blocked then welcome()
  elseif rank.view then rankPage()
  elseif S.help then helpPage()
  elseif not S.balance then welcome()
  else playPage() end
  flush()
end

local function startDrop()
  if request or not S.balance or S.tick or S.guard or S.game.pot>0 then return end
  if S.balance<cost(S.game) then
    S.msg="LOW BALANCE"
    stopAuto()
    melody({8,5,1},"bass")
    return
  end
  local g=outcome(S.game)
  beginBank("wit",cost(g),g)
end
local function collect()
  local g=S.game
  if not request and g.pot>0 and not S.tick then beginBank("dep",g.pot,g) end
end
local function animate(g)
  S.game,S.tick,S.landed,S.msg=g,0,nil,""
  noteTimer,tune=nil,nil
  note("basedrum",12)
  actionTimer=os.startTimer(.05)
end
local function dropFrame()
  local g=S.game
  S.tick=S.tick+1
  if S.tick<(g.rows+1)*5 then
    actionTimer=os.startTimer(.05)
    if S.tick%5==0 then
      local row=S.tick/5
      local right=g.path[row+1]~=g.path[row]
      local key=({5,7,9,12,14,17,19,21})[1+(row-1)%8]
      note(right and "bell" or "harp",key+(right and 2 or 0),.8)
    end
  else
    S.tick,actionTimer,S.landed=nil,nil,true
    S.last={pot=g.pot,bet=cost(g),rate=g.rate}
    note("snare",12,.6)
    collect()
  end
end
local function finish(q,value)
  local g=q.game
  S.balance=value
  if g.rate>=100 then melody({5,9,12,17,21,24,17,24},"bell")
  elseif g.rate>=20 then melody({7,12,16,19,24},"chime")
  elseif g.rate>10 then melody({9,14,18},"guitar")
  elseif g.rate==10 then melody({8,12},"flute")
  else melody({9,4},"bass") end
  -- Keep the landing marker until the next ball or a settings change.
  g.pot,g.bet=0,nil
  S.msg=""
  S.guard=os.startTimer(.35)
  if S.auto then S.flow=os.startTimer(g.rate>=100 and 1.6 or .95) end
end
local function reply(sender,msg,protocol)
  local q=request
  if not q or sender~=cfg.bank or protocol~=cfg.protocol or type(msg)~="table"
    or msg[1]~=q.kind.."R" or type(msg[2])~="boolean" then return false end
  local value=tonumber(msg[3])
  if msg[2] and (not value or value<0 or value~=value or value>=2^53) then return false end
  request,blocked=nil,nil
  -- A delayed response still settles its own card. Never move a bank
  -- balance, PIN, AUTO flag or open payout to a replacement card.
  local current=q.session==session and S.id==q.id
  if q.kind~="bal" then
    if (q.kind=="wit")==msg[2] then keep(q.id,q.game)
    else save(q.id,"done",q.game) end
  end
  if msg[2] then
    if q.kind=="dep" then rank.record(q.id,q.name,value,cost(q.game),q.game.pot)
    elseif q.kind=="bal" then rank.record(q.id,q.name,value) end
  end
  if not current then sync(true) return true end
  if not msg[2] then
    stopAuto()
    if q.kind=="bal" then
      S.pin=""
      S.msg=msg[3]=="Incorrect pin" and "WRONG PIN" or "CARD DECLINED"
    elseif q.kind=="wit" then S.msg="BET DECLINED"
    else S.msg="CREDIT DECLINED" end
    melody({6,2},"bass")
  elseif q.kind=="bal" then
    local entry=record(q.id)
    if entry and (entry.phase=="wit" or entry.phase=="dep") then
      S.pin="" S.msg="PENDING PAYMENT"
      terminal("Check bank log for disk "..q.id)
      return true
    end
    S.balance=value
    if entry and entry.phase=="play" then animate(entry.game)
    else
      S.game=fresh()
      S.msg=""
      melody({9,14,18,21},"harp")
    end
  elseif q.kind=="wit" then S.balance=value animate(q.game)
  else finish(q,value) end
  return true
end
local function rankInput(action)
  local v=rank.view
  if action=="closeRanks" then rank.view=nil
  elseif action=="casino" or action=="plinko" then rank.fetch(action,1)
  elseif action=="retry" then rank.fetch(v.mode,v.page)
  elseif action=="next" and v.rows and v.page<v.pages then rank.fetch(v.mode,v.page+1)
  elseif action=="prev" and v.rows and v.page>1 then rank.fetch(v.mode,v.page-1) end
end
local function input(action)
  if not action or blocked or problem then return end
  if rank.view then rankInput(action) return end
  if action=="stop" and S.auto then stopAuto() note("hat",8) return end
  if action=="sound" then
    muted=not muted
    note("harp",14)
    return
  end
  if request or S.tick or S.auto then return end
  if S.game and S.game.pot>0 then
    if action=="collect" then collect() end
    return
  end
  if action=="ranks" then rank.fetch("casino",1) note("chime",15) return end
  if action=="info" then S.help=1 note("guitar",12) return end
  if S.help then
    if action=="back" then S.help=nil
    elseif action=="page" then S.help=3-S.help end
    note("guitar",16)
    return
  end
  if not S.id then return end
  if not S.balance then
    if action=="<" then S.pin=sub(S.pin,1,-2) S.msg="" note("hat",10,.6)
    elseif action=="OK" then
      if #S.pin==cfg.pinDigits then beginBank("bal") else S.msg="ENTER 5 DIGITS" end
    elseif action:match("^%d$") and #S.pin<cfg.pinDigits then
      S.pin=S.pin..action S.msg="" note("harp",12,.5)
    end
    return
  end
  local g=S.game
  S.msg=""
  if action=="start" or action=="auto" then
    if S.guard then return end
    if action=="auto" then S.auto=true note("flute",16) end
    startDrop()
    return
  elseif action=="risk" then
    g.risk=g.risk%3+1
    note("guitar",5+4*g.risk)
  elseif action=="rows" then
    g.rows=g.rows==12 and 8 or g.rows+2
    note("xylophone",g.rows+2)
  elseif action=="less" or action=="more" then
    g.stake=max(1,min(#cfg.stakes,g.stake+(action=="less" and -1 or 1)))
    note("hat",6+g.stake,.8)
  else return end
  S.landed=nil
end
local function timed(id)
  if id==scene.timer then
    scene.timer=os.startTimer(scene.delay)
    scene.tick=(scene.tick+1)%240
    return mon~=nil and not (S.tick or S.help or rank.view)
  elseif request and id==request.timeout then
    blocked="BANK NOT RESPONDING"
    terminal("Timeout. Disk "..request.id.." / "..request.kind..". Check bank log. No automatic retry.")
    reset(nil)
  elseif id==S.flow then
    S.flow=nil
    if S.auto then startDrop() end
  elseif id==actionTimer then
    dropFrame()
  elseif id==S.guard then S.guard=nil return false
  elseif id==noteTimer then nextNote() return false
  else return false end
  return true
end
local function click(x,y)
  x,y=(x-dx-1)*2+1,(y-dy-1)*3+1
  for _,b in ipairs(buttons) do
    if x>=b.x and x<b.x+b.w and y>=b.y and y<b.y+b.h then input(b.action) break end
  end
end
local function run()
  configure()
  sync(true)
  draw()
  refreshTimer=os.startTimer(.6)
  scene.timer=os.startTimer(scene.delay)
  rank.tick()
  local leaving
  while true do
    local ev,a,b,c=os.pullEventRaw()
    local action=admin.event(ev,a)
    local update=false
    if action=="exit" or action=="reboot" then
      leaving=action
      stopAuto()
      if request and not blocked then print("Waiting for the bank...") end
    elseif action=="handled" then
      -- Admin keystrokes never reach the PIN form.
    elseif ev=="peripheral" or ev=="peripheral_detach" or ev=="monitor_resize" and a==cfg.monitor then
      local previous=drive
      configure()
      sync(previous~=drive or ev=="peripheral_detach" and (a==drive or a==cfg.wire or a==cfg.monitor))
      update=true
    elseif ev=="disk" or ev=="disk_eject" then
      update=sync(a==drive)
    elseif ev=="rednet_message" then
      if c==cfg.protocol then
        local changed=sync(false)
        update=reply(a,b,c) or changed
      else update=rank.receive(a,b,c) end
    elseif ev=="timer" then
      if a==rank.timer then rank.tick()
      elseif rank.view and a==rank.view.timeout then rank.view.offline=true update=true
      elseif a==refreshTimer then
        refreshTimer=os.startTimer(.6)
        update=sync(false)
      else
        local changed=false
        if a==S.flow or (a==actionTimer and S.tick and S.tick%5==4) then changed=sync(false) end
        update=timed(a) or changed
      end
    elseif ev=="monitor_touch" and a==cfg.monitor and mon and not leaving then
      if not sync(false) then click(b,c) end
      update=true
    elseif (ev=="char" or ev=="key") and not S.balance and not sync(false) then
      if ev=="char" then input(a)
      elseif a==keys.enter then input("OK")
      elseif a==keys.backspace then input("<") end
      update=true
    end
    if leaving and (not request or blocked) then rank.flush() return leaving end
    if update then draw() end
  end
end
local ok,why=pcall(run)
if mon then pcall(function() mon.setBackgroundColor(32768) mon.clear() end) end
if left then pcall(rednet.close,cfg.bankSide) end
if not ok then error(why,0) end
if why=="reboot" then os.reboot() end
