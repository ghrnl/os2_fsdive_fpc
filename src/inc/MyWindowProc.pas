{***************************************************************************
 *
 * Name          : MyWindowProc
 *
 * Description   : It is the window procedure of this program.
 *
 * Concepts      :
 *
 * Parameters    : Message parameter 1
 *                 Message parameter 2
 *
 * Return        : calling WinDefWindowProc
 *
 ***************************************************************************}

// MRESULT EXPENTRY MyWindowProc ( HWND h_wnd, ULONG msg, MPARAM mp1, MPARAM mp2 )
function MyWindowProc ( h_wnd: HWND; msg: ULONG; mp1, mp2: pointer ): pointer; cdecl; export;
var
       _pointl: POINTL;                   { Point to offset from Desktop    }
          _swp: SWP;                      { Window position                 }
         h_rgn: HRGN;                     { Region handle                   }
          h_ps: HPS;                      { Presentation Space handle       }
          rcls: array[0..50-1] of RECTL;  { Rectangle coordinates           }
        rgnCtl: RGNRECT;                  { Processing control structure    }
     p_winData: PWINDATA;                 { Pointer to window data          }
  SetupBlitter: TSETUP_BLITTER;           { structure for DiveSetupBlitter  }

begin
    // Get the pointer to window data
    
    p_winData := PWINDATA(WinQueryWindowULong (h_wnd, 0));
    if( p_winData <>nil ) then
    begin
        case ( msg ) of
        {}
        WM_COMMAND: begin
            case ( SHORT1FROMMP ( mp1 ) ) of
             {}
             ID_SNAP: begin
                {}
                    // Use the initial width and height of the window such that
                    // ** the actual video area equals the source width and height.
                    
                    // Set the new size of the window, but don't move it.
                    
                    WinSetWindowPos ( p_winData^.hwndFrame, HWND_TOP,
                            100, 100,
                            p_winData^.cxWidthWindow,
                            p_winData^.cyHeightWindow,
                            SWP_SIZE or SWP_ACTIVATE or SWP_SHOW );
                end;

             ID_QUERY: begin

                // Get the screen capabilities
                // to display in the dialog box.

                DiveCapsx.pFormatData    := @fccFormats;
                DiveCapsx.ulFormatLength := 120;
                DiveCapsx.ulStructLen    := sizeof(TDIVE_CAPS);

                if ( DiveQueryCaps ( @DiveCapsx, DIVE_BUFFER_SCREEN ) <> 0 ) then
                begin
                    WinMessageBox( HWND_DESKTOP, HWND_DESKTOP,
                            'usage: FSDIVE failed to get screen capabilities.',
                            'Error!', 0, MB_OK or MB_MOVEABLE );
                end;

                WinDlgBox ( HWND_DESKTOP, p_winData^.hwndClient,
                        @MyDlgProc, 0,
                        ID_DIALOG, p_winData );
                end;

             ID_FULLSCR: begin           // GameSrvr

                WinSendMsg( p_winData^.hwndFrame, WM_SetVideoMode, pointer(WS_FullScreenDive), nil ); // GameSrvr
                if ( fFSBase ) then
                   ulWindowStyle := WS_FullScreenDive;
                end;    // GameSrvr

             ID_EXIT: begin              // Post to quit the dispatch message loop.

                WinSendMsg( p_winData^.hwndFrame, WM_SetVideoMode, pointer(WS_DesktopDive), nil ); // GameSrvr
                WinPostMsg ( h_wnd, WM_QUIT, nil, nil );
                end;

             ID_NEWTEXT: begin
                // Write new text string to the title bar
                
                WinSetWindowText ( p_winData^.hwndFrame, {(PSZ)} PChar(mp2) );
                end;
            end; {case}
            end; {WM_COMMAND}

        WM_VRNDISABLED: begin

            DiveSetupBlitter ( p_winData^.h_Dive, nil );
            end;

        WM_VRNENABLED: begin

            h_ps := WinGetPS ( h_wnd );

            if ( h_ps=0 ) then // if ( !h_ps )
               begin
               exit;
               end;

            h_rgn := GpiCreateRegion ( h_ps, 0, nil);

            if ( h_rgn <> 0 ) then
            begin
            //      NOTE: If mp1 is zero, then this was just a move message.
            //      Illustrate the visible region on a WM_VRNENABLE.

                WinQueryVisibleRegion ( h_wnd, h_rgn );
                rgnCtl.ircStart     := 0;
                rgnCtl.crc          := 50;
                rgnCtl.ulDirection  := 1;

                // Get the all ORed rectangles
                
                if GpiQueryRegionRects ( h_ps, h_rgn, nil, rgnCtl, rcls[0]) then
                begin

                // Now find the window position and size, relative to parent.

                    WinQueryWindowPos ( p_winData^.hwndClient, _swp );

                // Convert the point to offset from desktop lower left.

                    _pointl.x := _swp.x;
                    _pointl.y := _swp.y;

                    WinMapWindowPoints ( p_winData^.hwndFrame,
                            HWND_DESKTOP, _pointl, 1 );

                // Tell DIVE about the new settings.

                    SetupBlitter.ulStructLen       := sizeof( TSETUP_BLITTER );
                    SetupBlitter.fccSrcColorFormat := p_winData^.fccColorFormat;
                    SetupBlitter.ulSrcWidth        := p_winData^.ulWidth;
                    SetupBlitter.ulSrcHeight       := p_winData^.ulHeight;
                    SetupBlitter.ulSrcPosX         := 0;
                    SetupBlitter.ulSrcPosY         := 0;
                    SetupBlitter.fInvert           := 1; // TRUE;
                    SetupBlitter.ulDitherType      := 1;

                    SetupBlitter.fccDstColorFormat := FOURCC_SCRN;
                    SetupBlitter.ulDstWidth        := _swp.cx;
                    SetupBlitter.ulDstHeight       := _swp.cy;
                    SetupBlitter.lDstPosX          := 0;
                    SetupBlitter.lDstPosY          := 0;
                    SetupBlitter.lScreenPosX       := _pointl.x;
                    SetupBlitter.lScreenPosY       := _pointl.y;
                    SetupBlitter.ulNumDstRects     := rgnCtl.crcReturned;
                    SetupBlitter.pVisDstRects      := @rcls;

                    DiveSetupBlitter ( p_winData^.h_Dive, @SetupBlitter );

                    ulFramesToTime := 4;
                    ulNumFrames    := 1;
                end
                else
                begin
                    DiveSetupBlitter ( p_winData^.h_Dive, nil {0} );
                end;

                GpiDestroyRegion( h_ps, h_rgn );
            end;
            WinReleasePS( h_ps );
            end;

        WM_REALIZEPALETTE: begin
            // This tells DIVE that the physical palette may have changed.
            
            DiveSetDestinationPalette ( p_winData^.h_Dive, 0, 0, nil );
            end;

        WM_CLOSE: begin
             // Post to quit the dispatch message loop.

            WinPostMsg ( h_wnd, WM_QUIT, nil, nil );
            end;
        end; {case}
    end; {if}

    MyWindowProc := WinDefWindowProc ( h_wnd, msg, mp1, mp2 );
end; {MyWindowProc}

