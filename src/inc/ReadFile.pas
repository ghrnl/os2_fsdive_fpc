{***************************************************************************
 *
 * Name          : ReadFile
 *
 * Description   : It opens the file, and reads bitmap header and bitmap
 *                 palette, and reads image data to the buffer allocated
 *                 by DIVE APIs.
 *
 * Concepts      :
 *
 * Parameters    : Index for the file to open
 *                 Pointer to the file name to open
 *                 Pointer to window data
 *
 * Return        : 0 - succeed
 *                 1 - fail
 *
 ***************************************************************************}


// unsigned long ReadFile ( ULONG iFile, unsigned char *pszFile,
//        PWINDATA p_winData )

function ReadFile ( iFile: ULONG; pszFile: pChar; p_winData: PWINDATA ): cardinal;

var
     h_File: {HFILE} longint;                       { file handle                              }
     ulNumBytes: ULONG;                   { output for number of bytes actually read }
     ulFileLength: ULONG;                 { file length                              }
     pbBuffer: PBYTE;                     { pointer to the image/ temp. palette data }
     ulScanLineBytes: ULONG;              { output for number of bytes a scan line   }
     ulScanLines: ULONG;                  { output for height of the buffer          }
     pImgHdr: PBITMAPFILEHEADER2;         { pointer to bitmapheader                  }
     i: ULONG;
     pbTmpDst: PBYTE;                     { temporary destination pointer            }
     
     { extra }
const
     FILE_NORMAL = $0000;
var
     hlpptr: pointer;
     ii: longint;

begin

    // Attempt to open up the passed filename.
    
    if ( DosOpen ( pszFile, h_File, ulNumBytes, 0, FILE_NORMAL,
         OPEN_ACTION_OPEN_IF_EXISTS or OPEN_ACTION_FAIL_IF_NEW,
         OPEN_ACCESS_READONLY or OPEN_SHARE_DENYREADWRITE or
         OPEN_FLAGS_SEQUENTIAL or OPEN_FLAGS_NO_CACHE, nil ) <> 0 ) then
         exit( 1 );

    // Get the length of the file.
    
    DosSetFilePtr ( h_File, 0, FILE_END, ulFileLength );
    DosSetFilePtr ( h_File, 0, FILE_BEGIN, ulNumBytes );

    // Allocate memory for bitmap file header
    
    if ( DosAllocMem ( pImgHdr, sizeof(BITMAPFILEHEADER2),
         PAG_COMMIT or PAG_READ or PAG_WRITE) <> 0 ) then
    begin
        DosClose( h_File );
        exit( 2 );
    end;

    // Read from the beginning of the header to cbFix in BITMAPINFOHEADER
    // to know the length of the header.
    
    if ( DosRead ( h_File, pImgHdr^,
         sizeof(BITMAPFILEHEADER2) - sizeof(BITMAPINFOHEADER2) +
         sizeof(ULONG),
         ulNumBytes ) <> 0 ) then
    begin
        DosFreeMem( pImgHdr );
        DosClose( h_File );
        exit( 3 );
    end;

    // Read the rest of the header.
    
    // if ( DosRead ( hFile, (PBYTE)pImgHdr + ulNumBytes,
    // DosRead 2nd arg: obj not ptr
    hlpptr := pointer(pImgHdr) + ulNumBytes; // Note type of hlpptr... but need pointer typecast here
    if ( DosRead ( h_File, hlpptr^,
         pImgHdr^.bmp2.cbFix - sizeof(ULONG),
         ulNumBytes ) <> 0 ) then
    begin
        DosFreeMem( pImgHdr );
        DosClose( h_File );
        exit( 4 );
    end;

    p_winData^.ulnumColor := 1;

    // Check the bitmap header format --  new or old one.
    
    if ( pImgHdr^.bmp2.cbFix <> sizeof(BITMAPINFOHEADER) ) then
    begin
        //  Bitmap has new format (BITMAPFILEHEADER2)


        // Check bitmap header to see if it can support.
        

        // Set how many color bitmap data is supporting
        
        p_winData^.ulnumColor := p_winData^.ulnumColor shl {<<} pImgHdr^.bmp2.cBitCount;

        // Set bitmap width and height in pels.
        
        p_winData^.ulWidth  := pImgHdr^.bmp2.cx;
        p_winData^.ulHeight := pImgHdr^.bmp2.cy;

        // Calculate source line size.  It should be double word boundary.
        
        p_winData^.ulSrcLineSizeBytes := ((( pImgHdr^.bmp2.cx *
                ( pImgHdr^.bmp2.cBitCount shr {>>} 3 )) + 3 ) div 4 ) * 4;
        
        // Set bitmap color format.
        
        case ( pImgHdr^.bmp2.cBitCount ) of
        {}
         8: begin
            p_winData^.fccColorFormat := FOURCC_LUT8;
            // Allocate buffer for palette data in bitmap file.
            
            if ( DosAllocMem ( pPalette[iFile],
                 p_winData^.ulnumColor * sizeof(ULONG),
                 PAG_COMMIT or PAG_READ or PAG_WRITE) <> 0 ) then
            begin
                DosFreeMem( pImgHdr );
                DosClose( h_File );
                exit( 5 );
            end;

            // Read palette data.
            
            if ( DosRead ( h_File, pPalette[iFile]^,
                 p_winData^.ulnumColor * sizeof(ULONG),
                 ulNumBytes ) <> 0 ) then
            begin
                DosFreeMem( pImgHdr );
                DosFreeMem( pPalette[iFile] );
                DosClose( h_File );
                exit( 6 );
            end; {if}
            end;
          16: p_winData^.fccColorFormat := FOURCC_R565;
          24: p_winData^.fccColorFormat := FOURCC_BGR3;
        otherwise begin
            DosFreeMem( pImgHdr );
            DosClose( h_File );
            exit( 7 );
          end;
        end; {case}

    end
   else
    begin
        //  Bitmap has old format (BITMAPFILEHEADER)
        
        // Set how many color bitmap data is supporting
        
        p_winData^.ulnumColor := p_winData^.ulnumColor shl {<<} PBITMAPFILEHEADER(pImgHdr)^.bmp.cBitCount;

        // Set bitmap width and height in pels.
        
        p_winData^.ulWidth  := PBITMAPFILEHEADER(pImgHdr)^.bmp.cx;
        p_winData^.ulHeight := PBITMAPFILEHEADER(pImgHdr)^.bmp.cy;

        // Calculate source line size.  It should be double word boundary.
        
        // tricky brackets (??? think it is ok)
        p_winData^.ulSrcLineSizeBytes := (((  PBITMAPFILEHEADER(pImgHdr)^.bmp.cx *
                (PBITMAPFILEHEADER(pImgHdr)^.bmp.cBitCount shr {>>} 3 )) + 3 ) div 4 ) * 4;

        // Set bitmap coclor format.
        
        case ( PBITMAPFILEHEADER(pImgHdr)^.bmp.cBitCount ) of
        {}
         8: begin
            p_winData^.fccColorFormat := FOURCC_LUT8;
            // Allocate buffer for temporary palette data in bitmap file
            
            if ( DosAllocMem( pbBuffer,
                 p_winData^.ulnumColor * sizeof(RGB),
                 PAG_COMMIT or PAG_READ or PAG_WRITE) <> 0 ) then
            begin
                DosFreeMem( pImgHdr );
                DosClose( h_File );
                exit( 8 );
            end;
            if ( DosAllocMem ( pPalette[iFile],
                 p_winData^.ulnumColor * sizeof(ULONG),
                 PAG_COMMIT or PAG_READ or PAG_WRITE) <> 0 ) then
            begin
                DosFreeMem( pImgHdr );
                DosFreeMem( pbBuffer );
                DosClose( h_File );
                exit( 9 );
            end;

            // Read palette data
            
            if ( DosRead ( h_File, pbBuffer^,
                 p_winData^.ulnumColor * sizeof(RGB),
                 ulNumBytes ) <> 0 ) then
            begin
                DosFreeMem( pImgHdr );
                DosFreeMem( pbBuffer );
                DosFreeMem( pPalette[iFile] );
                DosClose( h_File );
                exit( 10 );
            end;

            // Make each color from 3 bytes to 4 bytes.
            
            pbTmpDst := pPalette[iFile];
            for i := 0 to p_winData^.ulnumColor-1 do
            begin
               for ii:=1 to 3 do begin
               // *pbTmpDst ++= *pbBuffer++;
               pbTmpDst^ := pbBuffer^;
               pbTmpDst  := pbTmpDst+1;
               pbBuffer  := pbBuffer+1;
               end;
               // *pbTmpDst ++= 0;
               pbTmpDst^:=0;
               pbTmpDst  := pbTmpDst+1;
            end;  // endfor

            DosFreeMem( pbBuffer ); 
          end;
         16: p_winData^.fccColorFormat := FOURCC_R565;
         24: p_winData^.fccColorFormat := FOURCC_BGR3;
        otherwise
            begin
                DosFreeMem( pImgHdr );
                DosClose( h_File );
                exit( 11 );
            end; {otherwise}
        end; // case

    end;
    
    // Allocate a buffer for image data
    
    if ( DiveAllocImageBuffer( p_winData^.h_Dive,
         ulImage[iFile],
         p_winData^.fccColorFormat,
         p_winData^.ulWidth,
         p_winData^.ulHeight,
         0, nil ) <> 0 ) then
    begin
        if ( p_winData^.fccColorFormat = FOURCC_LUT8 ) then
            DosFreeMem( pPalette[iFile] );
        DosClose( h_File );
        exit( 12 );
    end;
    
    if ( DiveBeginImageBufferAccess( p_winData^.h_Dive,
         ulImage[iFile],
         pbBuffer,
         ulScanLineBytes,
         ulScanLines ) <> 0 ) then
    begin
        DiveFreeImageBuffer( p_winData^.h_Dive, ulImage[iFile] );
        if ( p_winData^.fccColorFormat = FOURCC_LUT8 ) then
            DosFreeMem( pPalette[iFile] );
        DosClose( h_File );
        exit( 13 );
    end;

    // Read image data
    
    if ( DosRead( h_File, pbBuffer^,
         p_winData^.ulSrcLineSizeBytes * p_winData^.ulHeight,
         ulNumBytes ) <> 0 ) then
    begin
        DiveEndImageBufferAccess( p_winData^.h_Dive, ulImage[iFile] );
        DiveFreeImageBuffer( p_winData^.h_Dive, ulImage[iFile] );
        if ( p_winData^.fccColorFormat = FOURCC_LUT8 ) then
        begin
            DosFreeMem( pPalette[iFile] );
        end;
        DosClose( h_File );
        exit( 14 );
    end;

    // Close the file and release the access to the image buffer
    
    DosFreeMem( pImgHdr );
    DosClose( h_File );

    DiveEndImageBufferAccess ( p_winData^.h_Dive, ulImage[iFile] );
    
    ReadFile := 0
end; {ReadFile}

