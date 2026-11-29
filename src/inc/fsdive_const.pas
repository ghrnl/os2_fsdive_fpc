{ fsdive constants }

//#define WS_DesktopDive    0x00000000L   // Desktop dive window style
//#define WS_MaxDesktopDive 0x00000001L   // Maximized desktop dive window style
//#define WS_FullScreenDive 0x00000002L   // Full-screen 320x200x256 dive style

const
  WS_DesktopDive     = $00000000; // L   // Desktop dive window style
  WS_MaxDesktopDive  = $00000001; // L   // Maximized desktop dive window style
  WS_FullScreenDive  = $00000002; // L   // Full-screen 320x200x256 dive style

//  Default bitmap file name definitions
//       These files are used only when EXE is called without parameter.
// 20261022 needs full filespec ??? NO

// const or var
const
  pszDefFile: array[0..15] of ansistring = (
     '..\bmp\TPG20000.BMP',
     '..\bmp\TPG20001.BMP',
     '..\bmp\TPG20002.BMP',
     '..\bmp\TPG20003.BMP',
     '..\bmp\TPG20004.BMP',
     '..\bmp\TPG20005.BMP',
     '..\bmp\TPG20006.BMP',
     '..\bmp\TPG20007.BMP',
     '..\bmp\TPG20008.BMP',
     '..\bmp\TPG20009.BMP',
     '..\bmp\TPG20010.BMP',
     '..\bmp\TPG20011.BMP',
     '..\bmp\TPG20012.BMP',
     '..\bmp\TPG20013.BMP',
     '..\bmp\TPG20014.BMP',
     '..\bmp\TPG20015.BMP');

//  It is the definition how many time draw each bitmap
var
   ulDrawCnt: array[0..15] of longint = (1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1);
   
