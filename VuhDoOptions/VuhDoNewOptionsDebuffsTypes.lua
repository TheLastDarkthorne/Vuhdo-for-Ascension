-- Options > Debuffs > Types: which debuff types to track, and which one wins.

local VUHDO_TYPE_ROWS = {
	["CUSTOM"] = { "Custom", VUHDO_I18N_CUSTOM, VUHDO_DEBUFF_TYPE_CUSTOM },
	["MAGIC"] = { "Magic", VUHDO_I18N_MAGIC, VUHDO_DEBUFF_TYPE_MAGIC },
	["CURSE"] = { "Curse", VUHDO_I18N_CURSE, VUHDO_DEBUFF_TYPE_CURSE },
	["POISON"] = { "Poison", VUHDO_I18N_POISON, VUHDO_DEBUFF_TYPE_POISON },
	["DISEASE"] = { "Disease", VUHDO_I18N_DISEASE, VUHDO_DEBUFF_TYPE_DISEASE },
	["OTHER"] = { "Other", VUHDO_I18N_DEBUFF_OTHER, nil },
};

local VUHDO_FIRST_ROW_Y = -32;
local VUHDO_ROW_HEIGHT = 35;



--
function VUHDO_debuffTypeRowOnLoad(aRow, aKind)
	local tName = aRow:GetName();
	local tInfo = VUHDO_TYPE_ROWS[aKind];
	local tTrackButton = VUHDO_GLOBAL[tName .. "TrackCheckButton"];
	local tSwatch = VUHDO_GLOBAL[tName .. "ColorTexture"];

	aRow["kind"] = aKind;
	VUHDO_GLOBAL[tName .. "NameLabelLabel"]:SetText(tInfo[2]);

	if ("CUSTOM" == aKind) then
		tTrackButton:Hide(); -- set for each custom debuff on the Custom tab
	else
		VUHDO_lnfSetModel(tTrackButton, "VUHDO_CONFIG.DEBUFF_TRACK." .. aKind);
		if ("OTHER" == aKind) then
			VUHDO_lnfSetTooltip(tTrackButton, VUHDO_I18N_TT_DEBUFF_OTHER);
		else
			VUHDO_lnfSetTooltip(tTrackButton, VUHDO_I18N_TT_DEBUFF_TRACK);
		end
	end

	if (tInfo[3] ~= nil) then
		VUHDO_lnfSetModel(tSwatch, "VUHDO_PANEL_SETUP.BAR_COLORS.DEBUFF" .. tInfo[3]);
		VUHDO_lnfInitColorSwatch(tSwatch, VUHDO_I18N_DEBUFF_COLOR, tInfo[2]);
		VUHDO_lnfSetTooltip(tSwatch, VUHDO_I18N_TT_DEBUFF_COLOR);
	else
		tSwatch:Hide();
	end
end



-- Puts the rows in priority order
function VUHDO_debuffTypesLayout()
	local tPanel = VuhDoNewOptionsDebuffsTypesListPanel;
	if (tPanel == nil or not VUHDO_isVariablesLoaded()) then
		return;
	end

	local tOrder = VUHDO_getDebuffPriority();
	for tCnt, tKind in ipairs(tOrder) do
		local tRow = VUHDO_GLOBAL[tPanel:GetName() .. VUHDO_TYPE_ROWS[tKind][1] .. "Row"];
		tRow:ClearAllPoints();
		tRow:SetPoint("TOPLEFT", tPanel, "TOPLEFT", 13, VUHDO_FIRST_ROW_Y - (tCnt - 1) * VUHDO_ROW_HEIGHT);

		if (tCnt > 1) then
			VUHDO_GLOBAL[tRow:GetName() .. "UpButton"]:Show();
		else
			VUHDO_GLOBAL[tRow:GetName() .. "UpButton"]:Hide();
		end
		if (tCnt < #tOrder) then
			VUHDO_GLOBAL[tRow:GetName() .. "DownButton"]:Show();
		else
			VUHDO_GLOBAL[tRow:GetName() .. "DownButton"]:Hide();
		end
	end
end



-- aDirection: -1 = up, 1 = down
function VUHDO_debuffTypeMoveClicked(aRow, aDirection)
	local tOrder = VUHDO_getDebuffPriority();
	for tCnt, tKind in ipairs(tOrder) do
		if (tKind == aRow["kind"]) then
			if (tOrder[tCnt + aDirection] ~= nil) then
				tOrder[tCnt], tOrder[tCnt + aDirection] = tOrder[tCnt + aDirection], tKind;
			end
			break;
		end
	end

	VUHDO_debuffTypesLayout();
	VUHDO_initDebuffs();
	if (not InCombatLockdown()) then
		VUHDO_timeReloadUI(0.3, true);
	end
end
