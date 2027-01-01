// The Homestead menu and the code lock's keypad.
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
    colorBackground[] = {0.149, 0.161, 0.173, 1}; colorBackgroundActive[] = {0.22, 0.235, 0.255, 1}; colorFocused[] = {0.149, 0.161, 0.173, 1}; colorBackgroundDisabled[] = {0.114, 0.125, 0.137, 1};
    period = 0; periodFocus = 0; periodOver = 0;
    offsetX = 0; offsetY = 0; offsetPressedX = 0; offsetPressedY = 0; colorShadow[] = {0, 0, 0, 0}; colorBorder[] = {0, 0, 0, 0}; borderSize = 0;
};

class HS_Line: RscText { idc = -1; colorBackground[] = {0.169, 0.18, 0.192, 1}; };
class HS_Mid: RscText { style = 2; shadow = 0; font = "RobotoCondensed"; sizeEx = TXT(0.019); colorText[] = {0.93, 0.91, 0.88, 1}; };
class HS_Badge: HS_Mid { font = "RobotoCondensedBold"; sizeEx = TXT(0.017); colorText[] = {0.09, 0.075, 0.04, 1}; colorBackground[] = {0.89, 0.647, 0.29, 1}; };
class HS_Row: HS_Mid { style = 0; font = "RobotoCondensedBold"; sizeEx = TXT(0.021); };
class HS_RowRight: HS_Row { style = 1; };
class HS_Hit: HS_Btn // an unseen button over a tab or a tile
{
    colorBackground[] = {0, 0, 0, 0}; colorBackgroundActive[] = {1, 1, 1, 0.06}; colorFocused[] = {0, 0, 0, 0}; colorBackgroundDisabled[] = {0, 0, 0, 0};
};
class RscControlsGroupNoHScrollbars;

class HS_Menu // tabs down the left, tiles in the middle, the chosen thing on the right. fn_menuFill makes the tabs and tiles.
{
    idd = 86100;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "uiNamespace setVariable ['HS_menu', _this select 0]";
    onUnload = "uiNamespace setVariable ['HS_menu', displayNull]";
    onKeyDown = "['key', _this select 1] call HS_fnc_menu";
    class ControlsBackground
    {
        class Dim: RscText { idc = -1; x = "safeZoneXAbs"; y = "safeZoneY"; w = "safeZoneWAbs"; h = "safeZoneH"; colorBackground[] = {0, 0, 0, 0.4}; };
        class Edge: HS_Line { colorBackground[] = {0.204, 0.22, 0.231, 1}; x = QUOTE_(safeZoneX + safeZoneW * 0.15625 - pixelW); y = QUOTE_(safeZoneY + safeZoneH * 0.1344 - pixelH); w = QUOTE_(safeZoneW * 0.6875 + 2 * pixelW); h = QUOTE_(safeZoneH * 0.7311 + 2 * pixelH); };
        class Back: RscText { idc = -1; x = GX(0.15625); y = GY(0.1344); w = GW(0.6875); h = GH(0.7311); colorBackground[] = {0.067, 0.075, 0.082, 0.98}; };
        class Line1: HS_Line { x = GX(0.21625); y = GY(0.1344); w = "pixelW"; h = GH(0.7311); };
        class Line2: HS_Line { x = GX(0.619375); y = GY(0.1344); w = "pixelW"; h = GH(0.7311); };
    };
    class Controls // places and sizes are those of Matt's chosen drawing, pictures\menu_v2_building.jpg (1600 x 900)
    {
        class Title: RscText { idc = 86111; shadow = 0; x = GX(0.226); y = GY(0.152); w = GW(0.18); h = GH(0.045); font = "RobotoCondensedBold"; sizeEx = TXT(0.033); colorText[] = {0.93, 0.91, 0.88, 1}; };
        class Where: RscStructuredText { idc = 86110; shadow = 0; x = GX(0.405); y = GY(0.164); w = GW(0.203); h = GH(0.035); size = TXT(0.02); };
        class List: RscListBox // out of sight: it keeps the choice, and the arrow keys move through it
        {
            idc = 86103; x = "safeZoneXAbs - 2"; y = "safeZoneY"; w = 0.5; h = 0.5;
            onLBSelChanged = "call HS_fnc_menuShow";
        };
        class Tiles: RscControlsGroupNoHScrollbars { idc = 86120; x = GX(0.230625); y = GY(0.2144); w = GW(0.386); h = GH(0.52); };
        class Empty: HS_Mid { idc = 86113; x = GX(0.23); y = GY(0.43); w = GW(0.375); h = GH(0.04); sizeEx = TXT(0.022); colorText[] = {0.56, 0.58, 0.6, 1}; };
        class Pic: RscPicture { idc = 86104; style = 2096; x = GX(0.635); y = GY(0.1589); w = GW(0.1931); h = GH(0.1889); text = ""; };
        class Name: RscText { idc = 86112; shadow = 0; x = GX(0.63); y = GY(0.345); w = GW(0.2); h = GH(0.045); font = "RobotoCondensedBold"; sizeEx = TXT(0.035); colorText[] = {0.93, 0.91, 0.88, 1}; };
        class Info: RscStructuredText { idc = 86105; shadow = 0; x = GX(0.63); y = GY(0.388); w = GW(0.2); h = GH(0.33); size = TXT(0.021); };
        class Note: RscStructuredText { idc = 86114; shadow = 0; x = GX(0.63); y = GY(0.6); w = GW(0.2); h = GH(0.1); size = TXT(0.021); };
        class Go: HS_Btn { idc = 86106; x = GX(0.635); y = GY(0.73); w = GW(0.1275); h = GH(0.0511); text = "Craft"; action = "['go'] call HS_fnc_menu"; };
        class Go5: HS_Btn { idc = 86107; x = GX(0.7675); y = GY(0.73); w = GW(0.0606); h = GH(0.0511); text = "x5"; action = "['go5'] call HS_fnc_menu"; };
        class Place: HS_Btn { idc = 86108; x = GX(0.635); y = GY(0.79); w = GW(0.1931); h = GH(0.0511); text = "Place"; action = "['place'] call HS_fnc_menu"; };
        // the wood there is to build with: in crates and vehicles close by, and on you
        class WoodBack: RscText { idc = 86130; x = GX(0.230625); y = GY(0.7411); w = GW(0.375); h = GH(0.1022); colorBackground[] = {0.114, 0.125, 0.137, 1}; };
        class WoodName: RscText { idc = 86131; shadow = 0; x = GX(0.236); y = GY(0.752); w = GW(0.15); h = GH(0.03); font = "RobotoCondensedBold"; sizeEx = TXT(0.021); colorText[] = {0.93, 0.91, 0.88, 1}; text = "Wood in reach"; };
        class WoodAll: WoodName { idc = 86132; style = 1; x = GX(0.45); w = GW(0.15); colorText[] = {0.612, 0.776, 0.47, 1}; text = ""; };
        class WoodLeft: RscText { idc = 86133; x = GX(0.240625); y = GY(0.7911); w = GW(0.355); h = GH(0.0078); colorBackground[] = {0.204, 0.22, 0.231, 1}; };
        class WoodNear: WoodLeft { idc = 86134; colorBackground[] = {0.612, 0.776, 0.47, 1}; };
        class WoodOwn: WoodLeft { idc = 86135; colorBackground[] = {0.56, 0.58, 0.6, 1}; };
        class WoodText: RscText { idc = 86136; shadow = 0; x = GX(0.236); y = GY(0.804); w = GW(0.36); h = GH(0.028); font = "RobotoCondensed"; sizeEx = TXT(0.0185); colorText[] = {0.56, 0.58, 0.6, 1}; };
    };
};
class HS_CodeMenu
{
    idd = 86200;
    movingEnable = 0;
    class ControlsBackground
    {
        class Back: RscText { idc = -1; x = GX(0.41); y = GY(0.4); w = GW(0.18); h = GH(0.17); colorBackground[] = {0.067, 0.075, 0.082, 0.98}; };
        class Head: RscText { idc = 86201; x = GX(0.41); y = GY(0.4); w = GW(0.18); h = GH(0.035); colorBackground[] = {0.15, 0.16, 0.173, 1}; text = "Enter code"; sizeEx = TXT(0.024); };
    };
    class Controls
    {
        class Code: RscEdit { idc = 86202; style = 2; x = GX(0.43); y = GY(0.45); w = GW(0.14); h = GH(0.045); sizeEx = TXT(0.034); maxChars = 4; text = ""; };
        class Ok: HS_Btn { idc = 86203; default = 1; x = GX(0.43); y = GY(0.51); w = GW(0.14); h = GH(0.04); text = "OK"; action = "['ok'] call HS_fnc_code"; };
    };
};
