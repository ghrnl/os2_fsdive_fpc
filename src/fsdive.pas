{***************************************************************************
 *
 * Name          : Main
 *
 * Description   : This is main routine of this sample program.
 *
 * Concepts      :
 *
 * Parameters    : At command prompt, when the user start this EXE without
 *                 any parameters, like
 *                    FSDIVE
 *                 it shows 16 default bitmaps which has a sequence.
 *                 When the user specifies the names of bitmap file, like
 *                    FSDIVE XXXXXX.BMP YYYYYY.BMP
 *                 it shows the bitmaps specified at command line in turn.
 *
 * Return        : 1 - fail
 *                 0 - suceed
 *
 ***************************************************************************}

program fsdive;

{$APPTYPE GUI}
{ MODE OBJFPC}
{$R fsdive.rc}

uses os2def, pmwin, pmgpi, mmbase, doscalls, dive, pmwindivext, pmbitmap,
   sysutils; {sysutils for format}

{$i pmgpi.inc}
{$i dive.inc}

type
  BOOL  = boolean;
  LONG  = longint;
  PLONG = ^LONG;
  TID   = cardinal;

{$i fsdive_const.pas}
{$i fsdive_hdr.pas}
{$i fsdive_globals.pas}

{$i SHORT1FROMMP.pas}
{$i SHORT2FROMMP.pas}

{$i FOURCC_const.pas}

{$i ReadFile.pas}
{ i ..\srcpas\ReadFile.pas}
{$i DirectMoveMem.pas}
{ i ..\srcpas\memcpy.pas}
{ i ..\srcpas\DirectMoveMem.pas}

const
  FOURCC_SCRN = 0;
  
  { threads }
  prtyc_IdleTime                = 1;
  prtys_Thread                  = 2;

{$i MyDlgProc.pas}
{ i ..\srcpas\MyDlgProc.pas}
{$i MyWindowProc.pas}

var
  h_mq: HMQ;                      { Message queue handle                 }
  q_msg: QMSG;                    { Message from message queue           }
  flCreate: ULONG;                { Window creation control flags        }
  i: ULONG;                       { Index for the files to open          }
  p_winData: PWINDATA;            { Pointer to window data               }
  cxWidthBorder: LONG;            { Size of width of vertical border     }
  cyWidthBorder: LONG;            { Size of width of horizontal border   }
  cyTitleBar: LONG;               { Size of title bar                    }
  cyMenu: LONG;                   { Size of menu                         }
  cxWindowPos: LONG;              { X position of frame window           }
  cyWindowPos: LONG;              { Y position of frame window           }

  szErrorBuf  : array [0..256-1] of char; // GameSrvr
  hmodGameSrvr: longint;                  // GameSrvr
  pfnInitGameFrameProc: PFN;              // GameSrvr : PFN Pointer to FuNction
  aulVersion  : array[0..2-1] of ULONG;   // OS/2 version number

var
   pvmi, ul: ULONG;
   nilptr: pointer=nil;
   
type
  hpFN = function(a: ULONG; b: ULONG): Pointer;
   
procedure data_init;
begin
  for i:=1 to 100-1 do
    fccFormats[i]:=0;
end; {data_init}

begin

    data_init;
   
    // Initialize the presentation manager, and create a message queue.

    h_ab := WinInitialize ( 0 );
    h_mq := WinCreateMsgQueue ( h_ab, 0 );
    
    // Allocate a buffer for the window data
    
    new(p_winData);

    // Get the screen capabilities, and if the system support only 16 colors
    // ** the sample should be terminated.
    
    DiveCapsx.pFormatData    := @fccFormats;
    DiveCapsx.ulFormatLength := 120;
    DiveCapsx.ulStructLen    := sizeof(TDIVE_CAPS);
    
    if ( DiveQueryCaps (@DiveCapsx, DIVE_BUFFER_SCREEN ) <> 0 ) then
    begin
        WinMessageBox( HWND_DESKTOP, HWND_DESKTOP,
                'usage: The sample program can not run on this system environment.',
                'FSDIVE.EXE - DIVE Sample', 0, MB_OK or MB_INFORMATION );
        dispose( p_winData );
        WinDestroyMsgQueue( h_mq );
        WinTerminate( h_ab );
        // return( 1 );
        halt( 1 );
    end;

    if ( DiveCapsx.ulDepth < 8 ) then
    begin
        WinMessageBox( HWND_DESKTOP, HWND_DESKTOP,
                'usage: The sample program can not run on this system environment.',
                'FSDIVE.EXE - DIVE Sample', 0, MB_OK or MB_INFORMATION );
        dispose( p_winData );
        WinDestroyMsgQueue( h_mq );
        WinTerminate( h_ab );
        // return( 1 );
        halt( 1 );
    end;

    // Get an instance of DIVE APIs.
    
    nilptr:=nil;
    if ( DiveOpen( p_winData^.h_Dive, 0 {FALSE}, nilptr {0} ) <> 0 ) then
    begin
        WinMessageBox( HWND_DESKTOP, HWND_DESKTOP,
                'usage: The sample program can not run on this system environment.',
                'FSDIVE.EXE - DIVE Sample', 0, MB_OK or MB_INFORMATION );
        dispose( p_winData );
        WinDestroyMsgQueue( h_mq );
        WinTerminate( h_ab );
        // return( 1 );
    end;

    // Read bitmap files

    if ( paramcount = 0 ) then     // Default case
    begin      // Read BMP file
        p_winData^.ulMaxFiles := 0;
        for i := 0 to MAX_FILE-1 do
        begin
            if ( ReadFile ( i, PChar(pszDefFile[i]), p_winData ) <> 0 ) then
            begin
                WinMessageBox( HWND_DESKTOP, HWND_DESKTOP,
                        'usage: FSDIVE failed to open bitmaps [1].',
                        'Error!', 0, MB_OK or MB_MOVEABLE );
                // return( 1 );
            end
            else
                p_winData^.ulMaxFiles := p_winData^.ulMaxFiles +1;
        end
    end
    else    // The case which the user specify bitmap file names
    begin
        if (( paramcount > 0 ) and ( paramcount <= MAX_FILE )) then
        begin
            for i := 1 to paramcount do
            begin
                if ( ReadFile( i-1, argv[i], p_winData ) <> 0 ) then // argv
                begin
                    WinMessageBox( HWND_DESKTOP, HWND_DESKTOP,
                            'usage: FSDIVE failed to open bitmaps [2a].',
                            'Error!', 0, MB_OK or MB_MOVEABLE );
                    dispose ( p_winData );
                    WinDestroyMsgQueue( h_mq );
                    WinTerminate( h_ab );
                    // return( 1 );
                end;
            end;
            p_winData^.ulMaxFiles := paramcount;
        end
        else
        begin
            WinMessageBox( HWND_DESKTOP, HWND_DESKTOP,
                    'usage: FSDIVE failed to open bitmaps [2b].',
                    'Error!', 0, MB_OK or MB_MOVEABLE );
            dispose ( p_winData );
            WinDestroyMsgQueue( h_mq );
            WinTerminate( h_ab );
            // return( 1 );
        end
    end;

    // Register a window class, and create a standard window.

    WinRegisterClass( h_ab, pszMyWindow, @MyWindowProc, 0, sizeof(ULONG) );

    flCreate := FCF_TASKLIST or FCF_SYSMENU  or FCF_TITLEBAR or FCF_ICON or
    FCF_SIZEBORDER or FCF_MINMAX or FCF_MENU or FCF_SHELLPOSITION;

    p_winData^.hwndFrame := WinCreateStdWindow( HWND_DESKTOP,
            WS_VISIBLE,
            @flCreate,
            pszMyWindow,
            pszTitleText,
            WS_SYNCPAINT or WS_VISIBLE,
            0, ID_MAINWND,
            @p_winData^.hwndClient);

    WinSetWindowULong( p_winData^.hwndClient, 0, ULONG(p_winData) );
    
    // DosQuerySysInfo( QSV_TIMER_INTERVAL, QSV_MAX_COMP_LENGTH, aulVersion, 8 ); // QSV_TIMER_INTERVAL 
    // writeln(aulVersion[0]);
    
    if false then begin
    
    DosQuerySysInfo( QSV_VERSION_MAJOR, QSV_VERSION_MINOR, aulVersion, 8 );
    
    if (aulVersion[0] = 20) and (aulVersion[1] <= 30 ) then
    begin
       fFSBase := FALSE;

       // GameSrvr ----------------------------------------------------begin---

       if ( 0 = DosLoadModule( szErrorBuf, 256, 'GAMESRVR', hmodGameSrvr ) ) then
       begin
           if ( 0 = DosQueryProcAddr( hmodGameSrvr, 1, nil, pfnInitGameFrameProc ) ) then
           begin
               hpFN(@pfnInitGameFrameProc^)( p_winData^.hwndFrame, 0 );
               pvmi := 0;
               ul   := 0;
               WinSendMsg( p_winData^.hwndFrame, WM_GetVideoModeTable, @pvmi, @ul );
               // WinSendMsg( p_winData^.hwndFrame, WM_GetVideoModeTable, nil,nil); // NOT OK WHY ???
           end
       end
       else
       begin
           WinMessageBox( HWND_DESKTOP, HWND_DESKTOP,
                   'usage: FSDIVE failed to load GAMESRVR.DLL.',
                   'Error!', 0, MB_OK or MB_MOVEABLE );
       end;

       // GameSrvr ----------------------------------------------------end-----
       
    end
    else
    begin
       fFSBase := TRUE;
       DosLoadModule( szErrorBuf, 256, 'PMMERGE', hmodGameSrvr );
       if ( 0 = DosQueryProcAddr( hmodGameSrvr, 6099, nil, pfnInitGameFrameProc ) ) then
       begin
           hpFN(@pfnInitGameFrameProc^)( p_winData^.hwndFrame, 0 ); // Range Error (...) here
       end
       else
       begin
           WinMessageBox( HWND_DESKTOP, HWND_DESKTOP,
                   'usage: FSDIVE failed to access FS functions.',
                   'Error!', 0, MB_OK or MB_MOVEABLE );
       end
    end;
    
    end; // if (not) false
    
    cxWidthBorder := WinQuerySysValue(HWND_DESKTOP, SV_CXSIZEBORDER);
    cyWidthBorder := WinQuerySysValue(HWND_DESKTOP, SV_CYSIZEBORDER);
    cyTitleBar    := WinQuerySysValue(HWND_DESKTOP, SV_CYTITLEBAR);
    cyMenu        := WinQuerySysValue(HWND_DESKTOP, SV_CYMENU);

    p_winData^.cxWidthWindow  := p_winData^.ulWidth + cxWidthBorder * 2;
    p_winData^.cyHeightWindow := p_winData^.ulHeight + (cyWidthBorder * 2 +
            cyTitleBar + cyMenu );

    cxWindowPos   := ( WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN)
            - p_winData^.cxWidthWindow ) div 2;
    cyWindowPos   := ( WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN)
            - p_winData^.cyHeightWindow ) div 2;
    
    // Set the window position and size.
    
    WinSetWindowPos (p_winData^.hwndFrame,
            HWND_TOP,
            cxWindowPos, cyWindowPos,
            p_winData^.cxWidthWindow, p_winData^.cyHeightWindow,
            SWP_SIZE or SWP_MOVE or SWP_SHOW or SWP_ACTIVATE);

    // Turn on visible region notification.
    
    WinSetVisibleRegionNotify( p_winData^.hwndClient, TRUE );

    // set the flag for the first time simulation of palette of bitmap data
    
    p_winData^.fChgSrcPalette := FALSE;

    // Send an invalidation message to the client.
    
    WinPostMsg( p_winData^.hwndFrame, WM_VRNENABLED, nil, nil );

    // Start up the blitting thread.
    
    if ( DosCreateThread( p_winData^.tidBlitThread,
         @DirectMoveMem,
         p_winData, 0, 8192) <> 0 ) then
    begin
        WinSetVisibleRegionNotify( p_winData^.hwndClient, FALSE );
        
        for i := 0 to p_winData^.ulMaxFiles-1 do
        begin
            DiveFreeImageBuffer( p_winData^.h_Dive, ulImage[i] );
        end;
        DiveClose( p_winData^.h_Dive );
        WinDestroyWindow( p_winData^.hwndFrame );
        dispose( p_winData );
        WinDestroyMsgQueue( h_mq );
        WinTerminate( h_ab );
        halt( 1 );
    end;

    // Set the priority of the blitting thread

    DosSetPriority( PRTYS_THREAD, PRTYC_IDLETIME,
            1, p_winData^.tidBlitThread );

    // While there are still messages, dispatch them.

    while ( WinGetMsg( h_ab, q_msg, 0, 0, 0 ) ) do
    begin
        WinDispatchMsg( h_ab, q_msg );
    end;

    // Set the variable to end the running thread, and wait for it to end.

    ulToEnd := 1;
    DosWaitThread( p_winData^.tidBlitThread, DCWW_WAIT );

    // Turn off visible region notification tidy up, and terminate.

    WinSetVisibleRegionNotify( p_winData^.hwndClient, FALSE );

    // Free the buffers allocated by DIVE and close DIVE
    
    for  i := 0 to p_winData^.ulMaxFiles-1 do 
    begin
        DiveFreeImageBuffer( p_winData^.h_Dive, ulImage[i] );
    end;
    DiveClose( p_winData^.h_Dive );

    if ( p_winData^.fccColorFormat = FOURCC_LUT8 ) then
    begin
        for  i := 0 to p_winData^.ulMaxFiles-1 do
        begin
            DosFreeMem( pPalette[i] );
        end;
    end;

    // Process termination

    WinDestroyWindow( p_winData^.hwndFrame );
    dispose( p_winData );
    WinDestroyMsgQueue( h_mq );
    WinTerminate( h_ab );
end.

