{ _ultoa - Convert Unsigned Long Integer to String         }
{ example: pString := _ultoa ( DiveCapsx.ulDepth, 10 )     }
{ 20261122 _ultoa: convert int to ascii (some string type) }
{ 20261129 ignore width                                    }
function _ultoa ( n: ULONG; width: integer ): ansistring;
begin
   _ultoa := format('%d',[n])+#0
end; {_ultoa}

