// The Homestead menu: groups on the left, what the chosen thing needs on the right.
#define GX(n) QUOTE_(safeZoneX + safeZoneW * (n))
#define GY(n) QUOTE_(safeZoneY + safeZoneH * (n))
#define GW(n) QUOTE_(safeZoneW * (n))
#define GH(n) QUOTE_(safeZoneH * (n))
#define TXT(n) QUOTE_(safeZoneH * (n))

class RscText;
class RscStructuredText;
class RscListBox;
class RscButton;
class RscPicture;
class RscEdit;

class HS_Btn: RscButton
{
    style = 2; shadow = 0; font = "RobotoCondensed"; sizeEx = TXT(0.022);
    colorText[] = {1, 1, 1, 1}; colorDisabled[] = {1, 1, 1, 0.3};
    colorBackground[] = {0.42, 0.29, 0.16, 0.95}; colorBackgroundActive[] = {0.62, 0.43, 0.22, 1}; colorFocused[] = {0.5, 0.35, 0.19, 1}; colorBackgroundDisabled[] = {0.16, 0.14, 0.12, 0.9};
    offsetX = 0; offsetY = 0; offsetPressedX = 0; offsetPressedY = 0; colorShadow[] = {0, 0, 0, 0}; colorBorder[] = {0, 0, 0, 0}; borderSize = 0;
};

class HS_Menu
{
    idd = 86100;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "uiNamespace setVariable ['HS_menu', _this select 0]";
    onUnload = "uiNamespace setVariable ['HS_menu', displayNull]";
    class ControlsBackground
    {
        class Back: RscText { idc = -1; x = GX(0.25); y = GY(0.18); w = GW(0.5); h = GH(0.62); colorBackground[] = {0.07, 0.06, 0.05, 0.92}; };
        class Head: RscText { idc = -1; x = GX(0.25); y = GY(0.18); w = GW(0.5); h = GH(0.04); colorBackground[] = {0.42, 0.29, 0.16, 1}; text = "  HOMESTEAD"; font = "RobotoCondensedBold"; sizeEx = TXT(0.028); };
    };
    class Controls
    {
        class Where: RscText { idc = 86110; style = 1; x = GX(0.4); y = GY(0.18); w = GW(0.345); h = GH(0.04); sizeEx = TXT(0.02); };
        class TabCraft: HS_Btn { idc = 86101; x = GX(0.255); y = GY(0.23); w = GW(0.12); h = GH(0.035); text = "Craft"; action = "HS_tab = 'craft'; call HS_fnc_menuFill; ctrlSetFocus ((uiNamespace getVariable 'HS_menu') displayCtrl 86103)"; };
        class TabBuild: HS_Btn { idc = 86102; x = GX(0.38); y = GY(0.23); w = GW(0.12); h = GH(0.035); text = "Place"; action = "HS_tab = 'build'; call HS_fnc_menuFill; ctrlSetFocus ((uiNamespace getVariable 'HS_menu') displayCtrl 86103)"; };
        class List: RscListBox
        {
            idc = 86103; x = GX(0.255); y = GY(0.275); w = GW(0.245); h = GH(0.515); rowHeight = QUOTE_(safeZoneH * 0.042); sizeEx = TXT(0.023);
            colorBackground[] = {0, 0, 0, 0.35}; colorSelect[] = {1, 1, 1, 1}; colorSelect2[] = {1, 1, 1, 1}; colorSelectBackground[] = {0.42, 0.29, 0.16, 0.9}; colorSelectBackground2[] = {0.42, 0.29, 0.16, 0.9};
            onLBSelChanged = "call HS_fnc_menuShow";
            onLBDblClick = "['go'] call HS_fnc_menu";
        };
        class Pic: RscPicture { idc = 86104; style = 2096; x = GX(0.52); y = GY(0.235); w = GW(0.21); h = GH(0.22); text = ""; };
        class Info: RscStructuredText { idc = 86105; x = GX(0.51); y = GY(0.465); w = GW(0.23); h = GH(0.255); size = TXT(0.023); };
        class Go: HS_Btn { idc = 86106; x = GX(0.51); y = GY(0.745); w = GW(0.11); h = GH(0.045); text = "Craft"; action = "['go'] call HS_fnc_menu"; };
        class Go5: HS_Btn { idc = 86107; x = GX(0.63); y = GY(0.745); w = GW(0.11); h = GH(0.045); text = "Craft 5"; action = "['go5'] call HS_fnc_menu"; };
    };
};

class HS_CodeMenu
{
    idd = 86200;
    movingEnable = 0;
    class ControlsBackground
    {
        class Back: RscText { idc = -1; x = GX(0.41); y = GY(0.4); w = GW(0.18); h = GH(0.17); colorBackground[] = {0.07, 0.06, 0.05, 0.92}; };
        class Head: RscText { idc = 86201; x = GX(0.41); y = GY(0.4); w = GW(0.18); h = GH(0.035); colorBackground[] = {0.42, 0.29, 0.16, 1}; text = "Enter code"; sizeEx = TXT(0.024); };
    };
    class Controls
    {
        class Code: RscEdit { idc = 86202; style = 2; x = GX(0.43); y = GY(0.45); w = GW(0.14); h = GH(0.045); sizeEx = TXT(0.034); maxChars = 4; text = ""; };
        class Ok: HS_Btn { idc = 86203; default = 1; x = GX(0.43); y = GY(0.51); w = GW(0.14); h = GH(0.04); text = "OK"; action = "['ok'] call HS_fnc_code"; };
    };
};
