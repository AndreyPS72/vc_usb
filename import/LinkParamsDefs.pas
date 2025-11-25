unit LinkParamsDefs;

{$MODE DelphiUnicode}{$CODEPAGE UTF8}{$H+}

interface

uses
  Classes, SysUtils
  , LinkTypes
  ;


Type

    TLinkInterface = (stComPort, stLptPort, stUsbPort, stEthernetPort, stFile);

    TImportFunctions = array [TDeviceID] of TImportLink;


    TLinkParameters = record

    LinkInterface: TLinkInterface;

    DataTypes : TEnabledFatTypes;     // разрешённые типы замеров для прибора

    ImportFunc : TImportFunctions;

    RepeatCount  : integer;

(*
    ComDelay     : Longword;
    Port         : byte;
    Parity       : TParity;
    StopBits     : TStopbits;
    DataBits     : TDatabits;
    FlowControl  : TFlowControl;
    BaudRate     : TBaudrate;

    LPTDosDriverEnable : boolean;
    ReadBufSize  : integer;
    WriteBufSize : integer;
*)

    IP              : UnicodeString;
    EthernetPort    : integer;
    EthDelay        : Longword;
(*
    LptPort         : integer;
    LptDelay        : Longword;
    LptPortAddres   : Longword;
*)
    FlashDirName	: UnicodeString;	// Директорий для чтения из файла

//    NameIni,
    PathTmp 		: UnicodeString;

end;



var LinkParams   : TLinkParameters;

procedure SetDefaultLinkParams(var Params: TLinkParameters);
procedure LoadIniLinkParams(var Params: TLinkParameters);
procedure SaveIniLinkParams(var Params: TLinkParameters);


implementation
uses LazFileUtils
  , DEFS
  ;




procedure SetDefaultLinkParams(var Params: TLinkParameters);
begin


  Params.DataTypes:=[];

(*
  Params.Port:=1;
  Params.Parity:= paNone;
  Params.StopBits:=sb10;
  Params.DataBits:=da8;
  Params.FlowControl := fcNone;
  Params.BaudRate  := br9600;
  Params.ReadBufSize:=9216;
  Params.WriteBufSize:=9216;
  Params.ComDelay     := 5000;
*)
  Params.LinkInterface  := stUsbPort;

(*
  Params.LptPort:=1;
  Params.LptDelay         := 250;
  Params.LptPortAddres    := $378;
*)

  Params.IP      := '192.168.0.1';
  Params.EthernetPort := 21173;
  Params.EthDelay         := 1000;

  Params.RepeatCount  := 3;

//  Params.NameIni  := CreateAbsolutePath(LinkNameIniFile, UserIniDir);
  Params.PathTmp := '';

  Params.FlashDirName := CreateAbsolutePath('\', ExtractFileDir(ParamStr(0)));

  FillChar(Params.ImportFunc, sizeof(Params.ImportFunc), 0);

end;




procedure LoadIniLinkParams(var Params: TLinkParameters);
var
  band : integer;
begin

SetDefaultLinkParams(Params);
try
(*
Params.Port:=ini.ReadInteger('Main','ComPort',1);
if (Params.Port<1) or (Params.Port>5) then Params.Port:=3;

  band:=ini.ReadInteger('Main','BaudRate',0);
  if (band<0)or(band>Length(BaudRateArray)-1) then band:=0;
  Params.BaudRate:=BaudRateByIndex(band);


  Params.LptPort:=ini.ReadInteger('Main','LptPort',1);
  if (Params.LptPort<1)or(Params.LptPort>4) then Params.LptPort:=1;

{$IFDEF NeedImport}
  Params.LPTDosDriverEnable:=ini.ReadBool('Main','LptDosDriver',false) and IsLptDosDriver();
{$ELSE}
  Params.LPTDosDriverEnable:=False;
{$ENDIF}
*)

  Params.LinkInterface:=TLinkInterface(UserIniFile.ReadInteger('Main','Status',ord(stUSBPort)));
  if (Params.LinkInterface<>stUsbPort) and
//     (Params.LinkInterface<>stComPort) and
//     (Params.LinkInterface<>stLptPort) and
     (Params.LinkInterface<>stEthernetPort) and
     (Params.LinkInterface<>stFile) then Params.LinkInterface:=stUSBPort;

  Params.RepeatCount    := UserIniFile.ReadInteger('Parameters','RepeatCount',3);
//  Params.ComDelay       := 5000;
  Params.IP             := UserIniFile.ReadString('Main','IP','192.168.0.1');
  Params.EthernetPort   := UserIniFile.ReadInteger('Main','EthernetPort', 21173);

  Params.PathTmp:=CreateAbsolutePath('TEMP', ExtractFileDir(ParamStr(0)));
  Params.FlashDirName := UserIniFile.ReadString('Main','FlashDir', ExtractFileDir(ParamStr(0)));


except
end;
end;




procedure SaveIniLinkParams(var Params: TLinkParameters);
begin

try

     UserIniFile.WriteInteger('Main','Status',ord(Params.LinkInterface));

     (*
     ini.WriteInteger('Main','ComPort',Params.Port);
     ini.WriteInteger('Main','BaudRate',BaudRateIndex(Params.BaudRate));
     ini.WriteInteger('Main','LptPort',Params.LptPort);
     ini.WriteBool   ('Main','LptDosDriver',Params.LPTDosDriverEnable);
*)
     UserIniFile.WriteString('Main','IP',Params.IP);
  	 UserIniFile.WriteInteger('Main','EthernetPort', Params.EthernetPort);
  	 UserIniFile.WriteString('Main','FlashDir',Params.FlashDirName);

     UserIniFile.WriteInteger('Parameters','RepeatCount',Params.RepeatCount);

     UserIniFile.UpdateFile;

except
end;
end;


end.

