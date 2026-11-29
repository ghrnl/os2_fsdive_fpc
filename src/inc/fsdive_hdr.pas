{*************************************************************************
 *
 * File Name        : FSDIVE.H
 *
 * Description      : global data header for FSDIVE.EXE
 *
 * Copyright        : COPYRIGHT IBM CORPORATION, 1991, 1992
 *
 *         DISCLAIMER OF WARRANTIES.  The following [enclosed] code is
 *         sample code created by IBM Corporation. This sample code is not
 *         part of any standard or IBM product and is provided to you solely
 *         for  the purpose of assisting you in the development of your
 *         applications.  The code is provided "AS IS", without
 *         warranty of any kind.  IBM shall not be liable for any damages
 *         arising out of your use of the sample code, even if they have been
 *         advised of the possibility of such damages.
 *
 ***************************************************************************}

//   Menu items definitions

const ID_MAINWND      = 256;
const ID_OPTIONS      = 257;
const ID_SNAP         = 258;
const ID_EXIT         = 259;
const ID_NEWTEXT      = 260;
const ID_QUERY        = 261;
const ID_DIRECT       = 263;
const ID_USEDIVE      = 264;
const ID_FULLSCR      = 265;

const ID_DIALOG      =  262;
const ID_EF_11       =   11;
const ID_EF_12       =   12;
const ID_EF_13       =   13;
const ID_EF_14       =   14;
const ID_EF_15       =   15;
const ID_EF_16       =   16;
const ID_EF_17       =   17;
const ID_EF_18       =   18;
const ID_EF_19       =   19;
const ID_EF_20       =   20;


const WM_GetVideoModeTable     = $04A2;
const WM_SetVideoMode          = $04A0;
const WM_NotifyVideoModeChange = $04A1;

//   Maximum number of files to support

const MAX_FILE   = 16;              { Maximum number of bitmap files    }

//   Window data structure

type

  WINDATA = record
       fStartBlit: BOOL;
       fVrnDisabled: BOOL;             { ????  Visual region enable/disable  }
       fChgSrcPalette: BOOL;           { Flag for change of source palette   }
       fDataInProcess: BOOL;           { ????  Visual region enable/disable  }

       fDirect: BOOL;                  { Indicates direct access or blit     }
       hwndFrame: HWND;                { Frame window handle                 }
       hwndClient: HWND;               { Client window handle                }
       h_Dive: HDIVE;                  { DIVE handle                         }
       ulnumColor: ULONG;              { Number of colors in bitmaps         }

       ulWidth: ULONG;                 { Bitmap width in pels                }
       ulHeight: ULONG;                { Bitmap Height in pels               }
       fccColorFormat: FOURCC;         { Bitmap color format                 }
       ulMaxFiles: ULONG;              { Number of bimap files showing       }

       tidBlitThread: TID;             { Thread ID for blitting routine      }
       ulSrcLineSizeBytes: ULONG;      { source linesize                     }
       cxWidthWindow: ULONG;           { Size of width of frame window       }

       cyHeightWindow: LONG;           { Size of height of frame window      }

       cxWidthBorder: LONG;            { Size of width of vertical border    }

       cyWidthBorder: LONG;            { Size of width of horizontal border  }
       cyTitleBar: LONG;               { Size of title bar                   }

       cyMenu: LONG;                   { Size of menu                        }

       cxWindowPos: LONG;              { X position of frame window          }
       cyWindowPos: LONG;              { Y position of frmae window          }


       plWindowPos: POINTL;            { Position of display window          }
       rcls: array[0..50-1] of RECTL;  { Visible region rectangles           }
       ulNumRcls: ULONG;               { Number of visible region rectangles }
       ulLineSizeBytes: ULONG;         { Size of scan line bounded by window }
       ulColorSizeBytes: ULONG;        { Number of bytes per pel             }

       s_wp: SWP;                      { Standard window position structure  }
  end;
  
  PWINDATA = ^WINDATA;

// typedef  PBYTE    *PPBYTE;

