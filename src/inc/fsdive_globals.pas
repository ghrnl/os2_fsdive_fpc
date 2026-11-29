// Global definitions
var
      h_ab: HAB;                           { PM anchor block handle            }
      ulImage: array[0..MAX_FILE-1] of ULONG;            { Image buffer numbers from Dive    }
      pPalette: array[0..MAX_FILE-1] of PBYTE;           { Pointer to bitmap palette area    }
      pszMyWindow:PSZ = 'MyWindow';        { Window class name                 }
      pszTitleText:PSZ = 'DIVE SAMPLE';    { Title bar text                    }
      ulToEnd:ULONG = 0;                   {                                   }
      DiveCapsx: TDIVE_CAPS;                {0}
      fccFormats: array[0..100-1] of FOURCC;                     {0}
      ulFramesToTime:ULONG=8;              { Interval of frames to get time    }
      ulNumFrames:ULONG=0;                 { Frame counter                     }
      ulWindowStyle:ULONG=WS_DesktopDive;   // current window style
      fFSBase:BOOL = TRUE;                  // FS DIVE support in base OS


