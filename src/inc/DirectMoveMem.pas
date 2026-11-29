{***************************************************************************
 *
 * Name          : DirectMoveMem
 *
 * Description   : It is calling DIVE bitblt function periodically.
 *                 And also it calculates how many frames per a second
 *                 is able to be blit to the screen.
 *
 * Concepts      :
 *
 * Parameters    : Pointer to window data
 *
 * Return        : VOID
 *
 ***************************************************************************}

procedure DirectMoveMem (parm1: pointer); cdecl; // !!! needs cdecl

const
        speed = 1; // larger values give higher frame rates. Values e.g. 1,2,4,8,...
var
        ulTime0, ulTime1: ULONG;          { output buffer for DosQuerySysInfo      }
        ulIndexImage: ULONG = 0;          { Index of bitmap data                   }
        achFrameRate: array [0..48-1] of CHAR;          { string buffer for WinSetWindowText     }
        ulFirstTime: ULONG=0;             { very first time flag for DiveSetSour.. }

        p_winData: PWINDATA;              { pointer to window data                 }
        ulCount:ULONG = 0;                { Counter for each bitmap                }
        { extra }
        cyclecount: ULONG = 0;

begin

    p_winData := PWINDATA(parm1);
    
   // while ( !ulToEnd )
    while ( ulToEnd=0 ) do
        begin

        // Check if it's time to start the blit-time counter.
        
        // if ( !ulNumFrames++ ) then
        // ulNumFrames := ulNumFrames+1; // POST-inc !!!
        if ( ulNumFrames=0 ) then
            DosQuerySysInfo ( QSV_MS_COUNT, QSV_MS_COUNT, ulTime0, 4 );
        ulNumFrames := ulNumFrames+1;

        { Check if need to change the source palette.
        **
        ** In this sample case, this API should be called only once at
        ** very first.  After this, it will not be called, because there is
        ** assumption that all bitmap data have the sample palette.
        }
        if (( p_winData^.fChgSrcPalette ) or (( ulFirstTime=0 ) and
            ( p_winData^.ulnumColor  = 256 )) ) then
            begin
            DiveSetSourcePalette ( p_winData^.h_Dive, 0,
                    p_winData^.ulnumColor,
                    pPalette[ulIndexImage] );
            ulFirstTime := $FFFF;
        end;

        // Blit the image using DiveBlit
        
        DiveBlitImage ( p_winData^.h_Dive,
                ulImage[ulIndexImage],
                DIVE_BUFFER_SCREEN );

        // Updated the index for the bitmap data to be drawn next.
        
        ulCount := ulCount+1;
        if ( ulCount >=  ulDrawCnt[ulIndexImage] ) then
            begin
            ulIndexImage := ulIndexImage+1;
            ulCount := 0;
        end;
        if ( ulIndexImage >= p_winData^.ulMaxFiles ) then
            ulIndexImage := 0;

        // Check to see if we have enough frames for a fairly accurate read.
        
        if ( ulNumFrames>=ulFramesToTime ) then
            begin
            DosQuerySysInfo ( QSV_MS_COUNT, QSV_MS_COUNT, ulTime1, 4 );
            ulTime1 := ulTime1 - ulTime0;
            if ( ulTime1>0 ) then begin
                {sprintf}
                achFrameRate := Format ( '%d: %d: %5.2f frames per second.',
                        [p_winData^.h_Dive, ulFramesToTime,
                        ulFramesToTime * 1000.0 / ulTime1 ])
            end
            else begin
                {sprintf}
                achFrameRate := Format('%d: %d: Lots of frames per second.',
                        [p_winData^.h_Dive, ulFramesToTime] );
            end;
            WinPostMsg ( p_winData^.hwndFrame, WM_COMMAND,
                         pointer(ID_NEWTEXT), @achFrameRate );
            ulNumFrames := 0;

            // Adjust number of frames to time based on last set.
            
            if ( ulTime1 < 250 ) then
               ulFramesToTime := ulFramesToTime shl {<<} 1;
            if ( ulTime1 > 3000 ) then
               ulFramesToTime := ulFramesToTime shr {>>} 1;
        end;

        // Let other threads and processes have some time.
        
        cyclecount := cyclecount + 1;
        if (cyclecount mod speed)=0 then
          DosSleep ( 1 );
    end; {while}
    // return;
end; {DirectMoveMem}

