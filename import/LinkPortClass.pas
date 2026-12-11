unit LinkPortClass;

{$MODE DelphiUnicode}
{$CODEPAGE UTF8}
{$H+}

{$IFNDEF Work}
{$OPTIMIZATION OFF, NOREGVAR, NOUNCERTAIN, NOSTACKFRAME, NOPEEPHOLE, NOLOOPUNROLL, NOTAILREC, NOORDERFIELDS, NOFASTMATH, NOREMOVEEMPTYPROCS, NOCSE, NODFA} //debug Для отладки
{$ENDIF}


interface
uses SysUtils, LCLIntf, LCLType
//    , PortIO
//    , CommInt
//    , ScktComp
    , LinkTypes
    , LinkParamsDefs
    , ssockets
    ;


type
    TLinkPort = class

    public
        IsOpen: boolean;
        PortState: TLinkResult;

    public
        constructor Create(); virtual;
        destructor Destroy; override;

        function OpenPort(var aLinkParams: TLinkParameters): TLinkResult; virtual; { инициализация порта }
        procedure ClosePort(); virtual;

        // Послать aSendBuf, затем принять aGetBuf
		function SendGetBuffer(const aSendBuf: pointer; const aSendBufLen: LongWord;
							  const aGetBuf: pointer; const aGetBufLen: LongWord): TLinkResult; virtual;

        // Послать aCommand, затем принять aGetBuf
		function SendCommandGetBuffer(var aCommand: TCommand;
							  const aGetBuf: pointer; const aGetBufLen: LongWord): TLinkResult; virtual;

    private
        // Очистить приёмный буфер
		procedure FlushRX(); virtual;
        // послать буфер
		function SendBuffer(const buf: pointer; const Len: LongWord): TLinkResult; virtual;
        // принять буфер
        function GetBuffer(const buf: pointer; const Len: longword): TLinkResult; virtual;
        // Пауза между SendBuffer и GetBuffer для медленных интерфейсов
        procedure WaitPause(); virtual;

        procedure SetCommand(const aCommand: longword; const aID: TID); virtual;

    private
        function WaitIn(const Count: Longword): boolean; virtual;
        function WaitOut(const Count: Longword): boolean; virtual;

end;

(*
type
    TComLinkPort = class (TLinkPort)

    private
        ComPort: TComm;

    private
        function WaitIn(const Count: Longword): boolean; override;
        function WaitOut(const Count: Longword): boolean; override;

    public
        function OpenPort(var aLinkParams: TLinkParameters): TLinkResult; override;
        procedure ClosePort(); override;

    private
		procedure FlushRX(); override;
		function SendBuffer(const buf: pointer; const Len: LongWord): TLinkResult; override;
        function GetBuffer(const buf: pointer; const Len: longword): TLinkResult; override;
        procedure WaitPause(); override;

end;



type
    TLptLinkPort = class (TLinkPort)

    private
        DLPortIO: TDLPrinterPortIO;

    public
        function OpenPort(var aLinkParams: TLinkParameters): TLinkResult; override;
        procedure ClosePort(); override;

        function ReadByte(const aAddr: word): Byte;
        procedure WriteByte(const aAddr: word; const aByte: Byte);

    private
		function SendBuffer(const buf: pointer; const Len: LongWord): TLinkResult; override;
        function GetBuffer(const buf: pointer; const Len: longword): TLinkResult; override;
        procedure WaitPause(); override;

end;
*)


type
    TUsbLinkPort = class (TLinkPort)

    private
    	ProtocolVersion: LongWord;

        function UsbRead(const buf: pointer; const Len: integer): TLinkResult;
        function UsbWrite(const buf: pointer; const Len: integer): TLinkResult;


    public
        constructor Create(); override;
        destructor Destroy; override;

        function OpenPort(var aLinkParams: TLinkParameters): TLinkResult; override;
        procedure ClosePort(); override;

		function SendCommandGetBuffer(var aCommand: TCommand; const aGetBuf: pointer; const aGetBufLen: LongWord): TLinkResult; override;

    private
		procedure FlushRX(); override;
		function SendBuffer(const buf: pointer; const Len: LongWord): TLinkResult; override;
        function GetBuffer(const buf: pointer; const Len: longword): TLinkResult; override;

end;



type
    TEthernetLinkPort = class (TLinkPort)

    private
        ClientSocket: TInetSocket;
//        EthernetDelay: Longword;

    public
        constructor Create(); override;
        function OpenPort(var aLinkParams: TLinkParameters): TLinkResult; override;
        procedure ClosePort(); override;

    private
        function WaitIn(const Count: Longword): boolean; override;
    private
		procedure FlushRX(); override;
		function SendBuffer(const buf: pointer; const Len: LongWord): TLinkResult; override;
        function GetBuffer(const buf: pointer; const Len: longword): TLinkResult; override;

end;



type
    TFileLinkPort = class (TLinkPort)

    private
        FlashDirName: UnicodeString;
        FlashFilePos: LongWord;
        FlashFileID: LongWord;
        Command: LongWord;

		FlashFileHandle: SysUtils.THandle;

    private
        procedure CheckFileOpened();


    public
        constructor Create(); override;
        function OpenPort(var aLinkParams: TLinkParameters): TLinkResult; override;
        procedure ClosePort(); override;

		function SendCommandGetBuffer(var aCommand: TCommand; const aGetBuf: pointer; const aGetBufLen: LongWord): TLinkResult; override;
    private
		function SendBuffer(const buf: pointer; const Len: LongWord): TLinkResult; override;
        function GetBuffer(const buf: pointer; const Len: longword): TLinkResult; override;

        procedure SetCommand(const aCommand: longword; const aID: TID); override;

		function GetFlashFileName(): UnicodeString; virtual;

end;





implementation
uses Forms
    , StrUtils
    , LazFileUtils
    , LinkDefs
    , VCUSBHdr
    , LinkUtil
    ;


{ TLinkPort }

constructor TLinkPort.Create();
begin
inherited Create();

IsOpen:= False;
PortState:=ErrorInitPort;

end;


destructor TLinkPort.Destroy;
begin

IsOpen:= False;

inherited;

end;


function TLinkPort.OpenPort(var aLinkParams: TLinkParameters): TLinkResult;
begin
    PortState:=ErrorInitPort;
    Exit(PortState);
end;

procedure TLinkPort.ClosePort;
begin

IsOpen:= False;
end;

function TLinkPort.WaitIn(const Count: Longword): boolean;
begin
Result := StopLink;
end;

function TLinkPort.WaitOut(const Count: Longword): boolean;
begin
    Result := StopLink;
end;


function TLinkPort.SendBuffer(const buf: pointer; const Len: LongWord): TLinkResult;
begin

    PortState:=ErrorUnknown;

    if StopLink then
    	PortState := ErrorLinkStoping;

    Exit(PortState);
end;


function TLinkPort.GetBuffer(const buf: pointer; const Len: longword): TLinkResult;
begin

    PortState := ErrorUnknown;
    if StopLink then
    	PortState := ErrorLinkStoping;

    Exit(PortState);
end;



// Послать aSendBuf, затем принять aGetBuf
function TLinkPort.SendGetBuffer(const aSendBuf: pointer; const aSendBufLen: LongWord;
							  const aGetBuf: pointer; const aGetBufLen: LongWord): TLinkResult;
begin

	FlushRX();

    PortState := SendBuffer(aSendBuf, aSendBufLen);

    if PortState <> LinkResultOk then
    	Exit(PortState);

    WaitPause();

    PortState := GetBuffer(aGetBuf, aGetBufLen);
    Exit(PortState);

end;



// Послать aCommand, затем принять aGetBuf
function TLinkPort.SendCommandGetBuffer(var aCommand: TCommand;
							  const aGetBuf: pointer; const aGetBufLen: LongWord): TLinkResult;
begin

PortState := SendGetBuffer(@aCommand, szTCommand, aGetBuf, aGetBufLen);
Exit(PortState);

end;




procedure TLinkPort.SetCommand(const aCommand: longword; const aID: TID);
begin

end;


procedure TLinkPort.WaitPause;
begin
end;


procedure TLinkPort.FlushRX();
begin

end;


(*
{ TComLinkPort }

function TComLinkPort.OpenPort(var aLinkParams: TLinkParameters): integer;
begin
    Result := inherited OpenPort(aLinkParams);

    try

    	ComPort := TComm.Create(nil);

        case aLinkParams.Port of
            2: ComPort.DeviceName := 'COM2';
            3: ComPort.DeviceName := 'COM3';
            4: ComPort.DeviceName := 'COM4';
        else ComPort.DeviceName := 'COM1';
        end;

        ComPort.Parity := aLinkParams.Parity;
        ComPort.StopBits := aLinkParams.StopBits;
        ComPort.DataBits := aLinkParams.DataBits;
        ComPort.FlowControl := aLinkParams.FlowControl;
        ComPort.BaudRate := aLinkParams.BaudRate;
        ComPort.ReadBufSize := aLinkParams.ReadBufSize;
        ComPort.WriteBufSize := aLinkParams.WriteBufSize;

        ComPort.Open;
        IsOpen:= true;

    except
    end;

end;



procedure TComLinkPort.ClosePort();
begin

    try
        if (ComPort <> nil) then begin
            ComPort.PurgeIn;
            ComPort.PurgeOut;
            ComPort.Close;
            ComPort.Destroy;
        end;
    except
    end;
    ComPort := nil;

    inherited;
end;



function TComLinkPort.WaitIn(Count: Longword): boolean;
var
    FirstTickCount, Now, MSecs, w: Longword;
begin
    Result := inherited WaitIn(Count);
    if Result then
        Exit;

    try
        if StopLink then Exit;
        FirstTickCount := GetTickCount;
        MSecs := Count * 3 + FirstTickCount + 300;
        DelayWithSleep(10);
        repeat
            DelayWithSleep(1);
            Now := GetTickCount;
            w := ComPort.InQueCount;
            if w >= Count then begin
                Result := True;
                Exit;
            end;
            if StopLink then Exit;
        until (Now >= MSecs) or (Now < FirstTickCount);
    except
    end;

end;


function TComLinkPort.WaitOut(Count: Longword): boolean;
var
    FirstTickCount, Now, MSecs: Longword;
begin
    Result := inherited WaitOut(Count);
    if Result then
        Exit;

    try
        FirstTickCount := GetTickCount;
        MSecs := Count + FirstTickCount + 300;
        DelayWithSleep(10);
        repeat
            DelayWithSleep(1);
            Now := GetTickCount;
            if ComPort.OutQueCount = 0 then begin
                Result := True;
                Exit;
            end;
            if StopLink then Exit;
        until (Now >= MSecs) or (Now < FirstTickCount);
    except
    end;

end;



procedure TComLinkPort.FlushRX();
begin

	inherited FlushRX();

    try
        ComPort.PurgeIn;
        ComPort.PurgeOut;

    except
    end;
end;


function TComLinkPort.SendBuffer(buf: pointer; Len: LongWord): integer;
begin

	Result:=inherited SendBuffer(buf, Len);

    if StopLink then
        Exit;

    try

        ComPort.Write(Buf^, Len);
        WaitOut(Len);

        if StopLink then begin
            result := ErrorLinkStoping;
            Exit;
        end;

        result := LinkResultOk;
    except
    end;

end;





function TComLinkPort.GetBuffer(buf: pointer; Len: longword): integer;
begin

	Result:=inherited GetBuffer(buf, Len);

    if StopLink then
        Exit;

    try

        WaitIn(Len);
        if StopLink then begin
            result := ErrorLinkStoping;
            Exit;
        end;

        ComPort.Read(Buf^, Len);

        if CalcCRC(Buf^, Len - 2) <> ((PArrByte(Buf)^[Len - 1]) + PArrByte(Buf)^[Len] shl 8) then
            result := ErrorCRC
        else
        	result := LinkResultOk;

        ComPort.PurgeIn();
        DelayWithSleep(60);

    except
    end;

end;



procedure TComLinkPort.WaitPause;
begin
  inherited;
  DelayWithSleep(1);
end;

{ TLptLinkPort }

function TLptLinkPort.OpenPort(var aLinkParams: TLinkParameters): integer;
var b: Byte;
begin
    Result := inherited OpenPort(aLinkParams);

    try
        DLPortIO := TDLPrinterPortIO.Create(nil);

        //установить порт
        DLPortIO.LPTNumber := aLinkParams.LptPort;
        //считать адрес
        aLinkParams.LptPortAddres := DLPortIO.LPTBasePort;

        if aLinkParams.LptPortAddres = 0 then begin
            case aLinkParams.LptPort of
                1: aLinkParams.LptPortAddres := $378;
                2: aLinkParams.LptPortAddres := $278;
            end;
        end;
        // Open the DriverLINX driver
        DLPortIO.OpenDriver();

        if DLPortIO.ActiveHW and
        	(aLinkParams.LptPortAddres <> 0) then begin
            b := PortReadByte(aLinkParams.LptPortAddres + $402);
            b := (b and $0F) or (3 shl 4);
            PortWriteByte(aLinkParams.LptPortAddres + $402, b);
            IsOpen := True;
            result := LinkResultOk;
        end else begin
            case aLinkParams.LptPortAddres of
                0: result := ErrorInitPort;
            else
                result := ErrorInitDriverLPT;
            end;
        end;

    except
    end;

end;



procedure TLptLinkPort.ClosePort;
begin

        try
            if DLPortIO <> nil then begin
                DLPortIO.CloseDriver();
                DLPortIO.Destroy;
            end;
        except
        end;
        DLPortIO := nil;

  	inherited;
end;





function TLptLinkPort.SendBuffer(buf: pointer; Len: LongWord): integer;
begin

	Result:=inherited SendBuffer(buf, Len);

    if StopLink then
        Exit;

    try

        if not LPTWriteBlock(Buf^, Len) then
        	Exit;

        result := LinkResultOk;
    except
    end;

end;

function TLptLinkPort.GetBuffer(buf: pointer; Len: longword): integer;
begin

	Result:=inherited GetBuffer(buf, Len);

    if StopLink then
        Exit;

    try

        if not LPTReadBlock(buf^, Len) then begin
            if StopLink then
            	result := ErrorLinkStoping;
            Exit;
        end;

        if CalcCRC(Buf^, Len - 2) <> ((PArrByte(Buf)^[Len - 1]) + PArrByte(Buf)^[Len] shl 8) then
            result := ErrorCRC
        else
        	result := LinkResultOk;

    except
    end;

end;

function TLptLinkPort.ReadByte(aAddr: word): Byte;
begin
	if (DLPortIO <> nil) and
    	IsOpen and
        (not StopLink) then begin
            Result:= DLPortIO.Port[aAddr];
    end
    else
    	Result:= 0;
end;

procedure TLptLinkPort.WriteByte(aAddr: word; aByte: Byte);
begin
	if (DLPortIO <> nil) and
    	IsOpen and
        (not StopLink) then begin
            DLPortIO.Port[aAddr] := aByte;
    end
end;


procedure TLptLinkPort.WaitPause;
begin
  inherited;
  DelayWithSleep(1);
end;
*)



{ TUsbLinkPort }


constructor TUsbLinkPort.Create();
var res: integer;
begin
    inherited;

    res := InitUSB();
    if res = S_DRIVER_NOT_FOUND then begin
       PortState:=ErrorNoLibUSB;
    end else
    if res = S_FALSE then begin
       PortState:=ErrorIncorrectLibUSBVersion;
    end else
       PortState:=LinkResultOk;

    ProtocolVersion := 0;

end;


destructor TUsbLinkPort.Destroy;
begin

  DoneUSB();

  inherited;

end;


function TUsbLinkPort.OpenPort(var aLinkParams: TLinkParameters): TLinkResult;
begin
    PortState := inherited OpenPort(aLinkParams);

    try

        if VCUSBInit() = S_OK then begin
           PortState:=LinkResultOk;
           IsOpen:= true;
        end else begin
            PortState := ErrorFindDeviceUSB;
        end;
    except
    end;
    Exit(PortState);

end;


procedure TUsbLinkPort.ClosePort();
begin

	try
    	if IsOpen then begin
			VCUSBDone();
    		DelayWithSleep(1);
        end;

    except
    end;

    inherited;

end;


function TUsbLinkPort.UsbRead(const buf: pointer; const Len: integer): TLinkResult;
var
    buf_tmp: array[1..64] of byte;
    cbCount: DWORD;
begin
    PortState := ErrorUnknown;

    if (ProtocolVersion >= 201) then begin
        if VCUSBRead(Buf, Len, cbCount, DEFAULT_TIMEOUT) <> S_OK then
        	Exit(PortState);

    end else begin

        if (len div 64) > 0 then begin
            if VCUSBRead(Buf, (Len div 64) * 64, cbCount, DEFAULT_TIMEOUT) <> S_OK then
            	Exit(PortState);
            if StopLink then begin
            	PortState := ErrorLinkStoping;
            	Exit(PortState);
            end;
        end;
        FillChar(buf_tmp, 64, 0);
        if VCUSBRead(@buf_tmp, 64, cbCount, DEFAULT_TIMEOUT) <> S_OK then begin
            if (ProtocolVersion = 0) then begin
                // Может это новый прибор (>2.00) с невыровненным ответом ?
                if VCUSBRead(Buf, Len, cbCount, DEFAULT_TIMEOUT) <> S_OK then
                  	Exit(PortState);
            end
            else
        	     Exit(PortState);
        end else
            move(buf_tmp, PArrByte(Buf)^[(Len div 64) * 64 + 1], len mod 64);
    end;

    PortState := LinkResultOk;
    Exit(PortState);
end;



function TUsbLinkPort.UsbWrite(const buf: pointer; const Len: integer): TLinkResult;
var
    buf_tmp: array[1..64] of byte;
    cbCount: DWORD;
begin
    PortState := ErrorUnknown;

    if (ProtocolVersion >= 201) then begin
        if VCUSBWrite(Buf, Len, cbCount, DEFAULT_TIMEOUT) <> S_OK then begin
   	       Exit(PortState);
        end;
    end else begin
        if (len div 64) > 0 then begin
            if VCUSBWrite(Buf, (Len div 64) * 64, cbCount, DEFAULT_TIMEOUT) <> S_OK then begin
        	       Exit(PortState);
            end;
            if StopLink then begin
            	PortState := ErrorLinkStoping;
        	       Exit(PortState);
            end;
        end;
        FillChar(buf_tmp, 64, 0);
        move(PArrByte(Buf)^[(Len div 64) * 64 + 1], buf_tmp, len mod 64);
        if VCUSBWrite(@buf_tmp, 64, cbCount, DEFAULT_TIMEOUT) <> S_OK then begin
 	       Exit(PortState);
        end;

    end;

    PortState := LinkResultOk;
    Exit(PortState);
end;




procedure TUsbLinkPort.FlushRX();
var Buf: array [1..64] of byte;
	cbCount: DWORD;
begin
	inherited FlushRX();

    if VCUSBVersion() < VCUSB_VERSION222 then
    	Exit;

	try

        while VCUSBRead(@Buf, 64, cbCount, 1) = S_OK do begin
        	Application.ProcessMessages();
    		if StopLink then
        		Exit;
        end;

        while VCUSBRead(@Buf, 1, cbCount, 1) = S_OK do begin
        	Application.ProcessMessages();
    		if StopLink then
        		Exit;
        end;

    except
    end;

end;





function TUsbLinkPort.SendBuffer(const buf: pointer; const Len: LongWord): TLinkResult;
begin

	PortState:=inherited SendBuffer(buf, Len);

    if StopLink then
        Exit(PortState);

    try

        PortState := UsbWrite(Buf, Len);

    except
    end;

    Exit(PortState);

end;

function TUsbLinkPort.GetBuffer(const buf: pointer; const Len: longword): TLinkResult;
begin

	PortState:=inherited GetBuffer(buf, Len);

    if StopLink then
          Exit(PortState);

    try

        if UsbRead(Buf, Len) <> LinkResultOk then begin
            if StopLink then
            	PortState := ErrorLinkStoping
            else
            	PortState := ErrorDeviceNotResponded;
            Exit(PortState);
        end;

        if CalcCRC(Buf^, Len - 2) <> ((PArrByte(Buf)^[Len - 1]) + PArrByte(Buf)^[Len] shl 8) then
            PortState := ErrorCRC
        else
        	PortState := LinkResultOk;

    except
    end;

    Exit(PortState);
end;




function TUsbLinkPort.SendCommandGetBuffer(var aCommand: TCommand; const aGetBuf: pointer; const aGetBufLen: LongWord): TLinkResult;
begin

if aCommand.Command <> cmdTestPribor then begin
   PortState := inherited SendCommandGetBuffer(aCommand, aGetBuf, aGetBufLen);
end else begin

    ProtocolVersion := 0; // Эта команда обязательно использует Режим USB 1.1 = добить пакет до 64 байт
    PortState := inherited SendCommandGetBuffer(aCommand, aGetBuf, szTInfoPribor);
    if PortState = LinkResultOk then
        ProtocolVersion:= PInfoPribor(aGetBuf)^.Protokol;

end;
Exit(PortState);

end;




//function IsUserAnAdmin():boolean; external 'shell32' name 'IsUserAnAdmin';


{ TEthernetLinkPort }

const DefaultReadTimeout = 100; // мс

(*
procedure TEthernetLinkPort.ClientSocketError(Sender: TObject; Socket: TCustomWinSocket; ErrorEvent: TErrorEvent; var ErrorCode: Integer);
begin
ErrorCode:=0;

end;
*)


constructor TEthernetLinkPort.Create();
begin
    inherited;

    ClientSocket:= nil;
    PortState:=LinkResultOk;
end;



function TEthernetLinkPort.OpenPort(var aLinkParams: TLinkParameters): TLinkResult;
//var opt: Longword;
begin
    PortState := inherited OpenPort(aLinkParams);

//	EthernetDelay := aLinkParams.EthDelay;

    PortState := ErrorInitPort;
    try


        if (ClientSocket = nil) then begin
            ClientSocket := TInetSocket.Create(aLinkParams.IP, aLinkParams.EthernetPort, aLinkParams.EthDelay); // Port 21173
//            ClientSocket.OnError := ClientSocketError;
        end;

        try

            ClientSocket.IOTimeout:=DefaultReadTimeout;
            ClientSocket.SocketOptions := [soReuseAddr];
(*
			opt := 1;
			setsockopt(ClientSocket.Socket.SocketHandle, IPPROTO_TCP, TCP_NODELAY, @opt, sizeof(opt));

			opt := 1;
			setsockopt(ClientSocket.Socket.SocketHandle, SOL_SOCKET, SO_REUSEADDR, @opt, sizeof(opt));
*)
            DelayWithSleep(1);

            IsOpen:= true;
            PortState := LinkResultOk;
        except
        end;
    except
    end;

    Exit(PortState);

end;




procedure TEthernetLinkPort.ClosePort;
begin

        try
            if (ClientSocket <> nil) then begin
                FreeAndNil(ClientSocket);
                DelayWithSleep(1);
            end;
        except
        end;
        ClientSocket := nil;

  inherited;

end;


var tmpbufflush: array[0..1024 - 1] of byte;

procedure TEthernetLinkPort.FlushRX();
var lenrx: integer;
begin
(*
    if StopLink then
    	Exit;

    ClientSocket.IOTimeout:=0;
    Application.ProcessMessages();
    lenrx := ClientSocket.Handler.BytesAvailable();
    while lenrx > 0 do begin
        if lenrx > sizeof(tmpbufflush) then
            lenrx := sizeof(tmpbufflush);
        ClientSocket.Read(tmpbufflush, lenrx);
        lenrx := ClientSocket.Handler.BytesAvailable();
        Application.ProcessMessages();
        if StopLink then begin
            break;
        end;
    end;
    ClientSocket.IOTimeout:=DefaultReadTimeout;
*)
end;


function TEthernetLinkPort.SendBuffer(const buf: pointer; const Len: LongWord): TLinkResult;
begin

	PortState:=inherited SendBuffer(buf, Len);

    if StopLink then
        Exit(PortState);

    try
        ClientSocket.Write(Buf^, Len);

        PortState := LinkResultOk;
    except
    end;

    Exit(PortState);

end;



function TEthernetLinkPort.GetBuffer(const buf: pointer; const Len: longword): TLinkResult;
begin

	PortState:=inherited GetBuffer(buf, Len);

    if StopLink then
        Exit(PortState);

    try

//        WaitIn(Len);
        if StopLink then begin
            PortState := ErrorLinkStoping;
            Exit(PortState);
        end;

        if ClientSocket.Read(buf^, Len) < Integer(Len) then begin
            if StopLink then
            	PortState := ErrorLinkStoping;
            Exit(PortState);
        end;


        if CalcCRC(Buf^, Len - 2) <> ((PArrByte(Buf)^[Len - 1]) + PArrByte(Buf)^[Len] shl 8) then
            PortState := ErrorCRC
        else
        	PortState := LinkResultOk;

    except
    end;

    Exit(PortState);
end;




function TEthernetLinkPort.WaitIn(const Count: Longword): boolean;
var
    First, Now: QWord;
    len: integer;
begin
    Result := inherited WaitIn(Count);
    if Result then
        Exit;
(*
	try
        First := GetTResultickCount64();
        Now := First;
    	Application.ProcessMessages();
        len:=ClientSocket.Handler.BytesAvailable();
        while (len < Integer(Count)) and
            (Now<(First + EthernetDelay)) and
            (First <= Now) do begin
            if StopLink then begin
                Exit;
            end;
            DelayWithSleep(1);
            len:=ClientSocket.Handler.BytesAvailable();
            Now := GetTickCount64();
        end;

        if ClientSocket.Handler.BytesAvailable() >= Integer(Count) then begin
        	Result := True;
        end;
    except
    end;
*)
end;








{ TFileLinkPort }


constructor TFileLinkPort.Create();
begin
    inherited;

    FlashDirName:='';
    FlashFilePos:=0;
    FlashFileID:=0;
    Command:=0;

	FlashFileHandle:= 0;

    PortState:=LinkResultOk;
end;




function TFileLinkPort.OpenPort(var aLinkParams: TLinkParameters): TLinkResult;
begin

    if IsOpen then
    	ClosePort();

    inherited OpenPort(aLinkParams);

    FlashDirName:= aLinkParams.FlashDirName;
    FlashFilePos:= 0;
    FlashFileID:= 0;
    FlashFileHandle := 0;
    Command:= 0;

    PortState :=LinkResultOk;
    Exit(PortState);
end;


procedure TFileLinkPort.ClosePort;
begin                                       

        try
            if (FlashFileHandle > 0) then begin
            	FileClose(FlashFileHandle);
            end;
        except
        end;
        FlashFileHandle := 0;

  inherited;

end;



function TFileLinkPort.GetFlashFileName(): UnicodeString;
begin
if FlashFileID=$FFFFFFFF then Result:= CreateAbsolutePath('info.bin', FlashDirName)
	else Result:= CreateAbsolutePath(IntToStr(FlashFileID)+'.bin', FlashDirName);
end;



procedure TFileLinkPort.CheckFileOpened;
var FlashFileName: UnicodeString;
begin

if FlashFileHandle > 0 then
	Exit;

FlashFileName := GetFlashFileName();

FlashFileHandle := FileOpen(FlashFileName, fmOpenRead or fmShareDenyNone);
if FlashFileHandle = SysUtils.THandle(-1) then
   FlashFileHandle :=0;

FlashFilePos:= 0;

end;




function TFileLinkPort.GetBuffer(const buf: pointer; const Len: longword): TLinkResult;
begin

	PortState:=inherited GetBuffer(buf, Len);

    if StopLink then
        Exit(PortState);

    try

    	CheckFileOpened();

        FlashFilePos:=FileSeek(FlashFileHandle, FlashFilePos, 0);

        if FileRead(FlashFileHandle, buf^, Len) < Integer(Len) then begin
            if StopLink then
            	PortState := ErrorLinkStoping;
            Exit(PortState);
        end;
        FlashFilePos := FlashFilePos + Len;


        if CalcCRC(Buf^, Len - 2) <> ((PArrByte(Buf)^[Len - 1]) + PArrByte(Buf)^[Len] shl 8) then
            PortState := ErrorCRC
        else
        	PortState := LinkResultOk;

    except
    end;

    Exit(PortState);
end;


function TFileLinkPort.SendBuffer(const buf: pointer; const Len: LongWord): TLinkResult;
begin

	PortState := LinkResultOk;

    // из файла возможно только чтение

Exit(PortState);

end;



procedure TFileLinkPort.SetCommand(const aCommand: longword; const aID: TID);
begin
  inherited;

  if (Command <> aCommand) or
  	 (FlashFileID<>aID) then begin
        try
            if (FlashFileHandle > 0) then begin
            	FileClose(FlashFileHandle);
            end;
        except
        end;
        FlashFileHandle := 0;

        Command := aCommand;
        FlashFileID := aID;
  end;

  if Command = cmdTestPribor then
		FlashFileID := $FFFFFFFF;

end;


// Послать aCommand, затем принять aGetBuf
function TFileLinkPort.SendCommandGetBuffer(var aCommand: TCommand;
							  const aGetBuf: pointer; const aGetBufLen: LongWord): TLinkResult;
begin

if aCommand.Command = cmdReadData then begin
    if (aCommand.Param1dop<>$FF) then SetCommand(cmdReadData, (TID(aCommand.Param1dop) SHL 16) OR TID(aCommand.Param2))
                                 else SetCommand(cmdReadData, TID(aCommand.Param2));
end
    else SetCommand(aCommand.Command, 0);

PortState := inherited SendCommandGetBuffer(aCommand, aGetBuf, aGetBufLen);
Exit(PortState);

end;


end.


