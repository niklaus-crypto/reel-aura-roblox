-- Shared, read-only design data. All prices are in whole Cash.
local A = {}
A.tiers = {"Common","Uncommon","Rare","Legendary","Mythic"}
A.colors = {"D3F4FF","65FAC0","72BDFF","FFD057","FF84B6"}
A.waters = {
    {"Sunbell Bay",0,1,1,"38CCC8"},
    {"Mango Shoals",25,2,3,"F39B63"},
    {"Iris Strait",100,3,8,"A096EC"},
    {"Glacier Sound",300,4,21,"72D7FA"},
    {"Midnight Rift",750,5,55,"49589C"},
}
A.list = {}
local function species(name,kind,body,light,accent,trait)
    local i=#A.list+1
    local w,t=math.ceil(i/5),(i-1)%5+1
    local price=A.waters[w][4]*({1,2,4,9,20})[t]
    A.list[i]={name=name,kind=kind,palette={body,light,accent},trait=trait,
        tier=t,water=w,rate=price*30,sale=price*75,aura=A.waters[w][2]+({0,0,5,15,35})[t]}
end
species("Peach Puff","puff","FF8041","FFEAC2","2B8295","freckled crown")
species("Clover Claw","crab","00B098","F8ECA3","106184","clover crest")
species("Kitewing","ray","2872C6","ABECCD","FBD75F","striped wing")
species("Pepper Sail","shark","D64846","FFE4C9","613567","twin sail")
species("Sol Serpent","leviathan","EC862C","FFF4B4","D34857","sun halo")

species("Boba Bell","squid","914184","FFC096","782553","bubble hood")
species("Melon Maw","shark","3FA76A","FFE1B5","FF6465","watermelon fin")
species("Maraca Crab","crab","E6572E","FAD777","2E8F9F","rattle claw")
species("Petal Storm","ray","D94C83","FFE2D8","8F2665","petal fan")
species("Cindercoil","leviathan","77234B","FFB549","FA512A","ember mane")

species("Moon Dumpling","puff","9853E1","F1DBFF","433784","crescent")
species("Velvet Ink","squid","5548A9","8DC7FF","F66FBC","velvet ear")
species("Dusk Hammer","shark","434F9C","FED1AF","EB6491","hammer head")
species("Opera Queen","crab","7D2E65","FCE7BC","DF4D70","opera fan")
species("Astral Veil","ray","362679","9BE5FF","DD78FF","orbit rings")

species("Snowcap","crab","4C9DBB","F3F8FE","1A4279","snow mitt")
species("Narwhistle","shark","3071A3","DFFAFF","FFC553","golden horn")
species("Floe Ghost","ray","7DADF0","E2FFFF","295896","ice ribbon")
species("Boreal Bell","squid","208790","BEFFF3","7544B5","aurora hood")
species("Frost Regent","leviathan","316BB6","E7FBFF","5FE3EF","crystal crown")

species("Lamp Loon","puff","26336F","A3C3FA","FFB034","lantern")
species("Wisp Kraken","squid","782C71","FF9BDD","462858","ghost curls")
species("Vault Jaw","shark","392F62","F9B666","D45944","armour plates")
species("Mourning Star","ray","334063","9AC4D9","EF6C63","star tail")
species("Eclipse Eel","leviathan","231946","C3ABFF","EF5688","eclipse horns")
A.rods={{"Reed",0},{"Drift",140},{"Current",650},{"Tempest",2600},{"Zenith",8900}}
A.roles={Angler=90,Hunter=100,Creator=135}
A.relics={Prism=180,Shell=300}
A.promote=45
A.sponsor=25
-- Front windows for open, unclaimed plots. Never part of player inventory.
A.exhibits={
    {25,1,17,9},{14,20,3,22},{11,15,18,8},{2,5,6,4},{16,7,19,24}
}
A.galleryNames={"Coral Gallery","Sunset Gallery","Iris Gallery","Reef Gallery","Shell Gallery"}
function A.plate(d)
    return d.name.."\n"..A.tiers[d.tier].."   $"..d.rate.."/min"
end
A.limit=4
A.pods=8
A.plots=5
A.throw=1.94
A.sink=.86
A.reveal=1.26
A.encore=2.4
function A.depth(p)
    local level=1
    for i,w in ipairs(A.waters) do
        if p.aura>=w[2] and p.rod>=w[3] then level=i end
    end
    return level
end
function A.floorCost(f) return math.floor(60*3^(f-1)) end
function A.income(p)
    local sum=0
    for _,m in ipairs(p.bag) do
        if m.slot>0 then sum+=A.list[m.id].rate end
    end
    return sum
end
function A.wave(b,n)
    return b.start+(n-1)*b.period
end
function A.cursor(b,t)
    return 1-math.abs(((t-b.cast)/b.speed)%2-1)
end
return A
