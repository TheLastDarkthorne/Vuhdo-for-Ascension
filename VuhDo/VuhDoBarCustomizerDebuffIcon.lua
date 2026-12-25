
local VUHDO_FULL_DURATION_DEBUFFS = {
	[GetSpellInfo(73912)] = true, -- Necrotic Plague, Lich King
};



VUHDO_MAY_DEBUFF_ANIM = true;

local VUHDO_DEBUFF_ICONS = { };
local sScale, sIsAnim, sIsTimer, sIsStacks, sIsName;

-- BURST CACHE ---------------------------------------------------

local floor = floor;
local GetTime = GetTime;
local pairs = pairs;
local twipe = table.wipe;
local _ = _;

local VUHDO_GLOBAL = getfenv();

local VUHDO_getUnitButtons;
local VUHDO_getBarIconTimer
local VUHDO_getBarIconCounter
local VUHDO_getBarIconFrame
local VUHDO_getBarIcon
local VUHDO_getBarIconName

local VUHDO_CONFIG;
local sCuDeConfig;

function VUHDO_customDebuffIconsInitBurst()
 	-- functions
	VUHDO_getUnitButtons = VUHDO_GLOBAL["VUHDO_getUnitButtons"];
	VUHDO_getBarIconTimer = VUHDO_GLOBAL["VUHDO_getBarIconTimer"];
	VUHDO_getBarIconCounter = VUHDO_GLOBAL["VUHDO_getBarIconCounter"];
	VUHDO_getBarIconFrame = VUHDO_GLOBAL["VUHDO_getBarIconFrame"];
	VUHDO_getBarIcon = VUHDO_GLOBAL["VUHDO_getBarIcon"];
	VUHDO_getBarIconName = VUHDO_GLOBAL["VUHDO_getBarIconName"];

	VUHDO_CONFIG = VUHDO_GLOBAL["VUHDO_CONFIG"];
	sCuDeConfig = VUHDO_CONFIG["CUSTOM_DEBUFF"];
end

----------------------------------------------------

--
local tAliveTime;
local tDelta;
local tIconFrame;
local tCnt;
local tIconInfo;
local tTimestamp;
local tExpiry, tRemain;
local tStacks;
local sMaxIcons;
local tCuDeStoConfig;
local tIconIndex;

local function VUHDO_animateDebuffIcon(aButton, someIconInfos, aNow)
	for tCnt = 1, sMaxIcons do
		tIconIndex = tCnt + 39;
  	tIconInfo = someIconInfos[tCnt];
  	if (tIconInfo ~= nil) then
  		tCuDeStoConfig = sCuDeConfig["STORED_SETTINGS"][tIconInfo[3]];
     	if (tCuDeStoConfig == nil) then
     		sIsAnim = sCuDeConfig["animate"] and VUHDO_MAY_DEBUFF_ANIM;
     		sIsTimer = sCuDeConfig["timer"];
     		sIsStacks = sCuDeConfig["isStacks"];
     	else
     		sIsAnim = tCuDeStoConfig["animate"] and VUHDO_MAY_DEBUFF_ANIM;
     		sIsTimer = tCuDeStoConfig["timer"];
     		sIsStacks = tCuDeStoConfig["isStacks"];
     	end
     	sIsName = sCuDeConfig["isName"];
  		tExpiry = tIconInfo[4];

      if (sIsTimer and tExpiry ~= nil) then
      	tRemain = tExpiry - aNow;
      	if (tRemain >= 0 and (tRemain < 10 or VUHDO_FULL_DURATION_DEBUFFS[tIconInfo[3]])) then
      		VUHDO_getBarIconTimer(aButton, tIconIndex):SetText(floor(tRemain));
      	else
      		VUHDO_getBarIconTimer(aButton, tIconIndex):SetText("");
      	end
      end

	  	tStacks = tIconInfo[5];
      if (sIsStacks and (tStacks or 0) > 1) then
      	VUHDO_getBarIconCounter(aButton, tIconIndex):SetText(tStacks);
      else
      	VUHDO_getBarIconCounter(aButton, tIconIndex):SetText("");
      end

	  	tIconFrame = VUHDO_getBarIconFrame(aButton, tIconIndex);

    	if (tIconInfo[2] < 0) then
    		tTimestamp = aNow;
    		VUHDO_getBarIcon(aButton, tIconIndex):SetTexture(tIconInfo[1]);
    		if (sIsName) then
      		VUHDO_getBarIconName(aButton, tIconIndex):SetText(tIconInfo[3]);
      		VUHDO_getBarIconName(aButton, tIconIndex):SetAlpha(1);
      	end
    		tIconFrame:SetScale(0.7 * sScale);
    		tIconFrame:Show();

				if (sIsAnim) then
      		VUHDO_setDebuffAnimation(1.2);
      	end

    	else
    		tTimestamp = tIconInfo[2];
    	end

      tAliveTime = aNow - tTimestamp;
    	if (sIsAnim) then
      	if (tAliveTime <= 0.4) then
      		tIconFrame:SetScale((0.7 + (tAliveTime * 2.5)) * sScale);
      	elseif (tAliveTime <= 0.6) then
      		 -- Keep size
      	elseif (tAliveTime <= 1.1) then
      		tDelta = (tAliveTime - 0.6) * 2;
      		tIconFrame:SetScale((0.7 + (1 - tDelta)) * sScale);
      	end
      end

      if (sIsName and tAliveTime > 2) then
      	VUHDO_getBarIconName(aButton, tIconIndex):SetAlpha(0);
      end
  	end
  end
end



--
local tUnit, tIcon;
local tAllButtons, tButton;
local tNow;
local tCnt;
function VUHDO_updateAllDebuffIcons()
	tNow = GetTime();

	for tUnit, tIcon in pairs(VUHDO_DEBUFF_ICONS) do
		tAllButtons = VUHDO_getUnitButtons(tUnit);
		if (tAllButtons ~= nil) then
			for _, tButton in pairs(tAllButtons) do
				VUHDO_animateDebuffIcon(tButton, tIcon, tNow);
			end

			for tCnt = 1, sMaxIcons do
				if (tIcon[tCnt] ~= nil and tIcon[tCnt][2] < 0) then
		    	tIcon[tCnt][2] = tNow;
		    end
			end
		end
	end
end



-- 1 = icon, 2 = timestamp, 3 = name, 4 = expiration time, 5 = stacks
local tCnt;
local tSlot;
local tOldest;
function VUHDO_addDebuffIcon(aUnit, anIcon, aName, anExpiry, aStacks, anIsCustomDebuff)
	sScale = VUHDO_CONFIG["CUSTOM_DEBUFF"].scale;
	sMaxIcons = VUHDO_CONFIG["CUSTOM_DEBUFF"].max_num;

	if (VUHDO_DEBUFF_ICONS[aUnit] == nil) then
		VUHDO_DEBUFF_ICONS[aUnit] = { };
	end

	tOldest = GetTime();
	tSlot = 1;
	for tCnt = 1, sMaxIcons do
		if (VUHDO_DEBUFF_ICONS[aUnit][tCnt] == nil) then
			tSlot = tCnt;
			break;
		else
			if (VUHDO_DEBUFF_ICONS[aUnit][tCnt][2] > 0 and VUHDO_DEBUFF_ICONS[aUnit][tCnt][2] < tOldest) then
				tOldest = VUHDO_DEBUFF_ICONS[aUnit][tCnt][2];
				tSlot = tCnt;
			end
		end
	end

	VUHDO_DEBUFF_ICONS[aUnit][tSlot] = { anIcon, -1, aName, anExpiry, aStacks };
	VUHDO_updateHealthBarsFor(aUnit, VUHDO_UPDATE_RANGE);
end



--
local tCnt;
function VUHDO_updateDebuffIcon(aUnit, anIcon, aName, anExpiry, aStacks)
	if (VUHDO_DEBUFF_ICONS[aUnit] == nil) then
		VUHDO_DEBUFF_ICONS[aUnit] = { };
	end

	for tCnt = 1, sMaxIcons do
		if (VUHDO_DEBUFF_ICONS[aUnit][tCnt] ~= nil and VUHDO_DEBUFF_ICONS[aUnit][tCnt][3] == aName) then
			VUHDO_DEBUFF_ICONS[aUnit][tCnt] = { anIcon, VUHDO_DEBUFF_ICONS[aUnit][tCnt][2], aName, anExpiry, aStacks };
		end
	end
end



--
local tAllButtons2, tCnt2, tButton2;
local tMaxIcons;
function VUHDO_removeDebuffIcon(aUnit, aName)
	tAllButtons2 = VUHDO_getUnitButtons(aUnit);
	if (tAllButtons2 == nil) then
		return;
	end

	tMaxIcons = VUHDO_CONFIG["CUSTOM_DEBUFF"]["max_num"];
	for tCnt2 = 1, tMaxIcons do
		if (VUHDO_DEBUFF_ICONS[aUnit][tCnt2] ~= nil and VUHDO_DEBUFF_ICONS[aUnit][tCnt2][3] == aName) then
			VUHDO_DEBUFF_ICONS[aUnit][tCnt2][2] = 1; -- ~= -1, lock icon to not be processed by onupdate
			for _, tButton2 in pairs(tAllButtons2) do
				VUHDO_getBarIconFrame(tButton2, tCnt2 + 39):Hide();
			end

			VUHDO_DEBUFF_ICONS[aUnit][tCnt2] = nil;
		end
	end
end



--
local function VUHDO_isRankedHigher(aDebuff, anotherDebuff)
	if (aDebuff[5] ~= anotherDebuff[5]) then
		return aDebuff[5] < anotherDebuff[5];
	end
	return aDebuff[6] < anotherDebuff[6];
end



-- Shows the debuffs by rank, highest in the first slot. An icon that only changes its slot keeps its
-- timestamp, so it isn't animated again.
-- someDebuffs: name => 1 = icon, 2 = expiration time, 3 = stacks, 5 = rank, 6 = position among the auras
local tSorted = { };
local tShown = { };
local tIcons4, tEntry, tOldEntry, tDebuff4;
local tAllButtons4, tButton4, tSlot4;
local tIsNew;
function VUHDO_setRankedDebuffIcons(aUnit, someDebuffs)
	tIcons4 = VUHDO_DEBUFF_ICONS[aUnit];
	if (next(someDebuffs) == nil and (tIcons4 == nil or next(tIcons4) == nil)) then
		return;
	end

	if (tIcons4 == nil) then
		tIcons4 = { };
		VUHDO_DEBUFF_ICONS[aUnit] = tIcons4;
	end

	sScale = VUHDO_CONFIG["CUSTOM_DEBUFF"]["scale"];
	sMaxIcons = VUHDO_CONFIG["CUSTOM_DEBUFF"]["max_num"];

	twipe(tSorted);
	for tName, tDebuff in pairs(someDebuffs) do
		tDebuff[7] = tName;
		tinsert(tSorted, tDebuff);
	end
	table.sort(tSorted, VUHDO_isRankedHigher);

	twipe(tShown);
	for _, tShownEntry in pairs(tIcons4) do
		tShown[tShownEntry[3]] = tShownEntry;
	end

	tAllButtons4 = VUHDO_getUnitButtons(aUnit) or { };
	tIsNew = false;

	for tSlot4 = 1, 5 do
		tOldEntry = tIcons4[tSlot4];
		tDebuff4 = tSlot4 <= sMaxIcons and tSorted[tSlot4] or nil;

		if (tDebuff4 == nil) then
			if (tOldEntry ~= nil) then
				tIcons4[tSlot4] = nil;
				for _, tButton4 in pairs(tAllButtons4) do
					VUHDO_getBarIconFrame(tButton4, tSlot4 + 39):Hide();
				end
			end
		else
			tEntry = tShown[tDebuff4[7]];
			if (tEntry == nil) then
				tEntry = { tDebuff4[1], -1, tDebuff4[7], tDebuff4[2], tDebuff4[3] };
				tIsNew = true;
			else
				tEntry[1], tEntry[4], tEntry[5] = tDebuff4[1], tDebuff4[2], tDebuff4[3];
			end

			if (tEntry ~= tOldEntry) then
				tIcons4[tSlot4] = tEntry;
				for _, tButton4 in pairs(tAllButtons4) do
					VUHDO_getBarIconTimer(tButton4, tSlot4 + 39):SetText("");
					VUHDO_getBarIconCounter(tButton4, tSlot4 + 39):SetText("");
					VUHDO_getBarIconName(tButton4, tSlot4 + 39):SetText("");

					if (tEntry[2] >= 0) then -- new icons are set up by the next animation step
						VUHDO_getBarIcon(tButton4, tSlot4 + 39):SetTexture(tEntry[1]);
						VUHDO_getBarIconFrame(tButton4, tSlot4 + 39):SetScale(0.7 * sScale);
						VUHDO_getBarIconFrame(tButton4, tSlot4 + 39):Show();
					end
				end
			end
		end
	end

	if (tIsNew) then
		VUHDO_updateHealthBarsFor(aUnit, VUHDO_UPDATE_RANGE);
	end
end


--
local tAllButtons3, tCnt3, tButton3;
function VUHDO_removeAllDebuffIcons(aUnit)
	tAllButtons3 = VUHDO_getUnitButtons(aUnit);
	if (tAllButtons3 == nil) then
		return;
	end

	for _, tButton3 in pairs(tAllButtons3) do
		for tCnt3 = 1, 5 do
			VUHDO_getBarIconFrame(tButton3, tCnt3 + 39):Hide();
		end
	end

	if (VUHDO_DEBUFF_ICONS[aUnit] ~= nil) then
		twipe(VUHDO_DEBUFF_ICONS[aUnit]);
	end
end
