{***************************************************************************
 *
 * Name          : MyDlgProc
 *
 * Description   : It is the dialog procedure of this program.
 *
 * Concepts      :
 *
 * Parameters    : Message parameter 1
 *                 Message parameter 2
 *
 * Return        : calling WinDefDlgProc
 *
 ***************************************************************************}

// MRESULT EXPENTRY MyDlgProc ( HWND hwndDlg, ULONG msg, MPARAM mp1, MPARAM mp2 )
function MyDlgProc ( hwndDlg: HWND; msg: ULONG; mp1, mp2: pointer ): pointer; cdecl; export;

{ _ultoa - Convert Unsigned Long Integer to String }
{$i _ultoa.pas}

var
    pString: ansistring;

begin
    case ( msg ) of
    
    WM_INITDLG: begin

        WinSetFocus ( HWND_DESKTOP, hwndDlg );
        
        if ( not DiveCapsx.fScreenDirect ) then
            WinSetDlgItemText( hwndDlg, ID_EF_11, 'NO' )
        else
            WinSetDlgItemText( hwndDlg, ID_EF_11, 'YES' );

        if ( not DiveCapsx.fBankSwitched ) then
            WinSetDlgItemText( hwndDlg, ID_EF_12, 'NO' )
        else
            WinSetDlgItemText( hwndDlg, ID_EF_12, 'YES' );

        pString := _ultoa ( DiveCapsx.ulDepth, 10 );
        WinSetDlgItemText( hwndDlg, ID_EF_13, PChar(pString) );

        pString := _ultoa ( DiveCapsx.ulHorizontalResolution, 10 );
        WinSetDlgItemText( hwndDlg, ID_EF_14, PChar(pString) );

        pString := _ultoa ( DiveCapsx.ulVerticalResolution, 10 );
        WinSetDlgItemText( hwndDlg, ID_EF_15, PChar(pString) );

        pString := _ultoa ( DiveCapsx.ulScanLineBytes, 10 );
        WinSetDlgItemText( hwndDlg, ID_EF_16, PChar(pString) );

        case (DiveCapsx.fccColorEncoding) of
          FOURCC_LUT8: WinSetDlgItemText( hwndDlg, ID_EF_17, '256' );
          FOURCC_R565: WinSetDlgItemText( hwndDlg, ID_EF_17, '64K' );
          FOURCC_R555: WinSetDlgItemText( hwndDlg, ID_EF_17, '32K' );
          FOURCC_R664: WinSetDlgItemText( hwndDlg, ID_EF_17, '64K' );
          FOURCC_RGB3: WinSetDlgItemText( hwndDlg, ID_EF_17, '16M' );
          FOURCC_BGR3: WinSetDlgItemText( hwndDlg, ID_EF_17, '16M' );
          FOURCC_RGB4: WinSetDlgItemText( hwndDlg, ID_EF_17, '16M' );
          FOURCC_BGR4: WinSetDlgItemText( hwndDlg, ID_EF_17, '16M' );
        otherwise
          WinSetDlgItemText( hwndDlg, ID_EF_17, '???' );
        end; {case}

        pString := _ultoa ( DiveCapsx.ulApertureSize, 10 );
        WinSetDlgItemText( hwndDlg, ID_EF_18, PChar(pString) );

        pString := _ultoa ( DiveCapsx.ulInputFormats, 10 );
        WinSetDlgItemText( hwndDlg, ID_EF_19, PChar(pString) );

        pString := _ultoa ( DiveCapsx.ulOutputFormats, 10 );
        WinSetDlgItemText( hwndDlg, ID_EF_20, PChar(pString) );

        end;

    WM_COMMAND: begin
        case ( SHORT1FROMMP ( mp1 ) ) of
        
        DID_OK: begin
            WinDismissDlg( hwndDlg, 1 {TRUE} );
            end;
        end; {case}
        end;

    end; {case}
    
   MyDlgProc := WinDefDlgProc (hwndDlg, msg, mp1, mp2); // !!!
   
end; {MyDlgProc}

