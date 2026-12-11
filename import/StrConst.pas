unit Strconst;

{$MODE DelphiUnicode}
{$CODEPAGE UTF8}
{$H+}


interface

resourcestring
{$IFDEF Angl}
    {$I phrases.en.inc}
{$ELSE}
    {$I phrases.ru.inc}
    {$IFDEF Ariadna}
            {$I ariadna.ru.inc}
    {$ENDIF}
{$ENDIF}


implementation

end.

