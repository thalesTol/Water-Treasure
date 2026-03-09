local composer = require ("composer")
require "sqlite3"

--Step One: Initializing the database and creating the settings table
local data_path=system.pathForFile("data.db",system.DocumentsDirectory);
db=sqlite3.open(data_path);
print( "sqlite version " .. sqlite3.version() )

local sql= "CREATE TABLE IF NOT EXISTS settings (name,value);"
db:exec(sql);
db:exec[[CREATE TABLE IF NOT EXISTS Argolas (Argola,posicaoX,posicaoY,rotacao,Red,Green,Blue);]];


--Step Two: Saving settings to the database -- GUARDAR DADOS
function setSetting(name,value)   
    sql="DELETE FROM settings WHERE name='"..name.."'";
    db:exec( sql )
    
    --sql="INSERT INTO settings (name,value) VALUES ('"..name.."',"..value..");";
    --db:exec( sql )
    
end

--[[
function setSettingString(name,value)
    setSetting(name,"'"..value.."'");
end]]

--Step Three: Loading settings from the database -- LER DADOS
function getSetting(name) --para inteiros

    local sql="SELECT * FROM settings WHERE name='"..name.."'";
    local value=-1;

    for row in db:nrows(sql) do
        value=row.value;
    end    

    return name,value;
end

--[[
function getSettingString(name) --para strings
    local sql="SELECT * FROM settings WHERE name='"..name.."'";
    local value='';

    for row in db:nrows(sql) do
        value=row.value;
    end    

    return value;
end]]
vetor = {}
vetor[1] = getSetting("Daniel")
vetor[1],vetor[2] = getSetting("Tatiana")
print(vetor[1],vetor[2])
--[[
 The getSetting function will return a -1, which will let us know that the setting hasn't been saved.  
 The getSettingString will return a blank string.

The getSettingString function is completely optional.  
The only difference between it and the normal getSetting function is what is returned if nothing is found in the database.  

]]

--Step Four: Using our settings table
--[[
Now that we have the hard work done, we can easily load and save settings to a localized database.   
For example, we could mute the sound with the following statement:

-- setSetting('sound',false);

And we could utilize the setting in a global function for playing sounds:

-- function playSound(soundID)
--     if (getSetting('sound')) then
--         audio.play( soundID )
--     end
-- end

To turn the sound back on, we simply set the sound setting to true:

-- setSetting('sound',true);

The nice part about these functions is you can save strings or integers to the settings table and retrieve them easily.
 This allows you to do anything from saving a player's name to saving their high score.  
]]








composer.gotoScene( "menu")

--composer.removeScene("level1")