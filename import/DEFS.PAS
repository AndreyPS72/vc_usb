
{------------- Общие для всех описания ----------------------------}

unit DEFS;

{$MODE DelphiUnicode}{$CODEPAGE UTF8}{$H+}

interface
uses IniFiles, LCLIntf, LCLType, Forms, Zamhdr;


const BaseDir    = 'base';
      PspDir     = 'psp';
      IniDir     = 'config';
{$IFDEF MethodDiag}
      RulesDir   = 'rules';
{$ENDIF}

      ProgramtIniName = 'main.ini';
      UserIniName = 'user.ini';
      PreobrIniName  = 'transform.ini';

      ZamerFirstSymbol      = 'm';
      ZamerFirstSymbolUpper = 'M';

      // Для старой Delphi7 Win-версии v1..v4
      PlantDirFile_v1 = 'unit_d.inf';
      ObjectDirFile_v1  = 'unit_a.inf';
      PspExt_v1    = '.psp';
      NameExt_v1   = '.nam';
{$IFDEF NeedImport}
      RouteFirstSymbol_v1   = 'r';
      RouteFirstSymbolUpper_v1   = 'R';
{$ENDIF}
{$IFDEF Diana}
      RaschetFileName_v1='raschet'; // Diana
      ProtocolFileName_v1='protokol'; // Diana
{$ENDIF}
{$IFDEF MethodDiag}
      MtdExt     = '.mtd';
      RulesExt   = '.rul';
{$ENDIF}
//      RazgonVibegExt = '.vib';
      LongNotesName = 'lnotes.txt';


      // Для новой Lazarus Unicode-версии v8
      PlantDirFile_v8 = 'plant.infx';
      ObjectDirFile_v8  = 'object.infx';
      PspExt_v8     = '.pspx';
      NameExt_v8    = '.namx';
{$IFDEF NeedImport}
      RouteFirstSymbol_v8   = 'routex';
{$ENDIF}
{$IFDEF Diana}
      RaschetFileName_v8='diana_calcx'; // Diana
      ProtocolFileName_v8='diana_protx'; // Diana
{$ENDIF}

      EmptyReportTemplate = 'empty';


const ConfigIniDir : UnicodeString = '';
      BaseDirName : UnicodeString = '';
      PspDirName : UnicodeString = '';
      UserIniDir : UnicodeString = '';
{$IFDEF MethodDiag}
      RulesDirName : UnicodeString = '';
{$ENDIF}


const MaxNameLength    = 60;
//      MaxShortNameLength = 6;
//      MaxDirNameLength = 60;
//      MaxOneDirNameLength = 12;

Type TName       = UnicodeString;
     TShortName  = UnicodeString;
     TDirName    = UnicodeString;
     TOneDirName = UnicodeString;


{ Поддержка разных языков }
var   DateFormat : UnicodeString;
      TimeFormat : UnicodeString;
      ZeroDate   : UnicodeString;
      ZeroTime   : UnicodeString;


{--------------------- Описание доступа к БД --------------------------}

const MaxClassLevel    = 12;{ Max число уровней - с запасом }
      MaxClasesOnLevel = 9; { Max число разнородных классов на уровне - с запасом }

       { Уровень 1 - программа }
Type TClassLevel    = 1..MaxClassLevel;
     TClasesOnLevel = (LevelClass1,LevelClass2,LevelClass3,LevelClass4,LevelClass5,
                       LevelClass6,LevelClass7,LevelClass8,LevelClass9);

{ Маска для поиска по Eof, GetCurrentChild, Skip }     
Type TLevelMask = set of TClasesOnLevel;

const AllLevelMask : TLevelMask = [LevelClass1..LevelClass9];


Type TInTekData = ( { Входит ли данный узел с DBLevel в TekData }
                    tdIn,     { Да  - распахнуть узел }
                    tdNo,     { Нет }
                    tdLast);  { Последний - выбрать узел }

           { Obj1.Compare(Obj2) }
Type TCompareResult = (crLess,  { 1<2 }
                       crEqual, { 1=2 }
                       crMore); { 1>2 }

         { Значение, возвращаемое окнами }
Type TRetVal = (rvOk,rvCancel);


         { Поддержка механизма регистрации процедур }
Type TChangedInfo = { Что изменилось }
                    ({ciCreate,}
//                     ciCreateChild,        // Добавляется новый Child
                     ciDestroy,            // Удаляется объект
//                     ciDestroyChild,       // Удаляется Child: Info - Child
                     ciChangeName,         { Info - ^UnicodeString }
//                     ciChangeDir,          { Info - ^UnicodeString }
//                     ciChangePointer,
                     ciNewStamps           { Новые отсчеты - перерисовать }
                    );

{ Что делать с деревом после выполнения Click }
Type TClickedRet = (crNothing,         { Ничего }
                    crRefreshTree,     { Обновить всё дерево }
                    crRefreshSelectedAndDown,  { Обновить объекты текущий и ниже }
                    crRefreshSelected   { Только текущий }
                    );

{ Тип процедуры для регистрации True - разрегистрировались }
Type TMethodForRegister = function (aChangedInfo:TChangedInfo;Info:pointer): boolean of object;



     { Описания констант для классо-зависимые функций }
Type TClassInfo = (
      ciEditName          , { Длина Name текущего Level }
      ciNewClassName      , { Длина Name нижнего нового Level }
      ciDelClass          ,
      ciEditDir           ,
      ciNewClassDir
      );

       { Множество операций, доступных над классом }
Type  TOperMask = (omVisible          , { Видно в дереве }
                   omNew              ,
                   omEdit             ,
                   omDelete           ,
//                   omAxsView          , { Может смотреться непосредственно или его Child }
                   omAxsViewWave      , { Может смотреться непосредственно сигнал}
//                   omReadDAC          , { Читать замер (для Конфига) }
                   omMarkable         , { Можно пометить }
                   omDiag               { Можно диагностировать }
                  );
      TOperMaskSet = set of TOperMask;

Type TViewInfoParam = (
         ipViewRMS,   // Просмотр СКЗ
         ipViewInfo   // Просмотр инфы
         );

{ Тип инфы при получении имени для замеров }
Type TStrTip = (stFull          , { 60 символов }
                stShort         , {  4 символа  }
                stStantion      ,
                stCeh           ,
                stPodrazd       ,
                stUchastok      ,
                stMesto         ,
                stAgregat       ,
                stZamer         ,
                stFullPoint     , {  точка }
                stShortPoint    , {  2 символа - точка }
                stFullNapr      , {  направление }
                stShortNapr     , {  1 символ  - направление }
                stFullPointNapr , {  точка-направление }
                stShortPointNapr, {  точка-направление }
                stProg
                );

       { Для GetParent() }
const plProgram       = 1;
      plPspFile       = 2;
      plNameSet       = 2;
      plStation      = 2;
      plCeh           = 3;
      plPodrazd       = 4;
      plUchastok      = 5;
      plMesto         = 6;
      plAgregat       = 7;
      plZamer         = 8;
      plConfig        = 8;
      plMetodik       = 8;
      plRoute         = 8;
      plRaschet       = 8;
      plProtocol      = 8;
      plRazgonVibeg   = 8;
      plVChanel       = 9;
      plPoint         = 9;
      plNapr          =10;
      plNaprPreobr    =11;



Type PBufRec =^TBufRec;
     TBufRec = record    { один блок в буфере }
        Tip      : longint;       { тип сигнала }
        EdIzm    : longint;       { единицы измерения }
        ZDate    : TDateTime; { Дата замера.}
        SKZ      : double; { СКЗ.}
        Ampl     : double; { Максимальная амплитуда сигнала.}
        Faza     : double; { Общая фаза замера }
        X0       : double; { начальное значение по Х.}
        XN       : double; { конечное значение по Х.}
        dX       : double; { шаг по X.}
        Option   : byte; { 1-синхронный сигнал}
        AllX     : longint; { Количество отсчетов }
        Power    : double;
        Obor     : double; { Оборотная частота в Гц }
        Angle    : double; { угол отметчика }
        Offset   : double;
end;

Type  TGroupInfo = class
     public
     Prefix:UnicodeString;
     Prog:Integer;
end;

const MaxTechParam = 21; // 3 частоты вала + 14 температур подшипников + 4 запасных //50;
Type PTechParamStrings = ^TTechParamStrings;
     TTechParamStrings = record
       Params: array [1..MaxTechParam] of UnicodeString;
       Notes : UnicodeString;
     end;
     PTechParamVals =^TTechParamVals;
     TTechParamVals = record
       Params: array [1..MaxTechParam] of double;
       Notes : AnsiString;
     end;

Type PTileTransfer =^TTileTransfer;
     TTileTransfer = record
       ParentHor : boolean;
       ParentKol,
       SelfKol  : integer;
end;


const KolZamerType = 10;
Type TTypeName = record
       ZamerType : longint;
       Name      : UnicodeString;
end;

const TypeNames : array [1..KolZamerType] of TTypeName =
      ((ZamerType : ztSKZ         ; Name : 'СКЗ'),
       (ZamerType : ztSignal      ; Name : 'Сигнал'),
       (ZamerType : ztSpectr      ; Name : 'Спектр БПФ'),
       (ZamerType : ztSpectrPower ; Name : 'Спектр мощности'),
       (ZamerType : ztSpectrFurie ; Name : 'Спектр по Фурье'),
       (ZamerType : ztEnvelope    ; Name : 'Огибающая'),
       (ZamerType : ztSpectrOgib  ; Name : 'Спектр огибающей'),
       (ZamerType : ztGarmon      ; Name : 'Гармоники'),
       (ZamerType : ztKepstr      ; Name : 'Кепстр'),
       (ZamerType : ztPowerBand   ; Name : 'Мощность в полосе')
       );

Type TShortTypeName = record
       ZamerType : longint;
       Name      : UnicodeString;
end;

const ShortTypeNames : array [1..KolZamerType] of TShortTypeName =
      ((ZamerType : ztSKZ         ; Name : 'СКЗ'),
       (ZamerType : ztSignal      ; Name : 'CИ'),
       (ZamerType : ztSpectr      ; Name : 'СП'),
       (ZamerType : ztSpectrPower ; Name : 'СПМ'),
       (ZamerType : ztSpectrFurie ; Name : 'СПФ'),
       (ZamerType : ztEnvelope    ; Name : 'ОГ'),
       (ZamerType : ztSpectrOgib  ; Name : 'СПО'),
       (ZamerType : ztGarmon      ; Name : 'ГАР'),
       (ZamerType : ztKepstr      ; Name : 'КЕП'),
       (ZamerType : ztPowerBand   ; Name : 'МП')
       );

Type TEdIzmName = record
       ZamerEdIzm : longint;
       Name       : UnicodeString;
end;

const KolZamerEdIzm = 9;
const EdIzmNames : array [1..KolZamerEdIzm] of TEdIzmName =
      ((ZamerEdIzm : eiAcceleration         ; Name : 'Виброускорение'),
       (ZamerEdIzm : eiVelocity             ; Name : 'Виброскорость'),
       (ZamerEdIzm : eiDisplacement         ; Name : 'Виброперемещение'),
       (ZamerEdIzm : eiVolt                 ; Name : 'Напряжение'),
       (ZamerEdIzm : eiAmper                ; Name : 'Ток'),
       (ZamerEdIzm : eiOhm                  ; Name : 'Сопротивление'),
       (ZamerEdIzm : eiVt                   ; Name : 'Мощность'),
       (ZamerEdIzm : eiTemp                 ; Name : 'Температура'),
       (ZamerEdIzm : eiForce                ; Name : 'Сила')
       );


   { Таблица преобразований по проекциям :
     Tip откуда
     EdIzm откуда
     Tip куда
     EdIzm куда
     до 4 шагов
     Число - преобразования }
const MaxPreobrStep=4;
Type PPreobrTable =^TPreobrTable;
     TPreobrTable = array [1..KolZamerType,1..KolZamerEdIzm,1..KolZamerType,1..KolZamerEdIzm,1..MaxPreobrStep] of byte;

     PCanPreobrType =^TCanPreobrType;
     TCanPreobrType = array [1..KolZamerType,1..KolZamerType] of boolean;
     PCanPreobrEdIzm =^TCanPreobrEdIzm;
     TCanPreobrEdIzm = array [1..KolZamerEdIzm,1..KolZamerEdIzm] of boolean;

var PreobrTable    : TPreobrTable;
    CanPreobrType  : TCanPreobrType;
    CanPreobrEdIzm : TCanPreobrEdIzm;



const MaxPreobr = 10; { Число возможных шагов при преобразовании }


const BandTypeNonStandard = 0;
      BandType1 = 1; // 1 octave
      BandType2 = 2; // 1/2 octave
      BandType3 = 3; // 1/3 octave
const MaxPowerBand = 50; {Максимальное число полос доступных пользователю}

         { Хранит шаги преобразования }
Type TPreobr = record
// пока не используется        NonStandardPreobr: boolean;
        fType        : longint;
        fEdIzm       : longint;

        SourceType   ,
        SourceEdIzm  : longint;

        case longint of // fType

        ztSpectrFurie: (
            { Для спектра по Фурье }
            BeginTime    ,
            EndTime      ,
            BeginFreq    ,
            EndFreq      ,
            StepFreq     : double;
        );

        ztSpectrOgib: (
            { Для спектра огибающей }
            AutoSearchEnv : boolean;
            BandTypeEnv   : integer; // BandTypeNonStandard..BandType3
            MinFreqEnv    : double;
            MaxFreqEnv    : double;
        );

        ztPowerBand: (
            { Для мощности в полосе }
            PowerBandType : integer; // BandTypeNonStandard..BandType3

            CountFreq     : integer; { число введенных полос для нестандартных }
            ArrayFreq     : array [0..MaxPowerBand-1,0..1] of double;
        );
(*
        // Пока не используется
        ztOther: (
            NonStdPreobr : array [1..MaxPreobr] of record
                             Tip   : longint;
                             Param : longint;
            end;
        );
*)
end;

const prIllegal          = 0; { Нельзя преобразовать }
      prNone             = 1; { Ничего не делать }
      prIntegral         = 2; { Интегрирование }
      prDifferencial     = 3; { Дифференцирование }
      prFFT              = 4; { БПФ }
      prGarmon           = 5; { Выделение гармоник  }

         { Дополнительные :O }
      prDigitFFT         = 6; { Цифровое БПФ }
      prDigitFiltr       = 7; { Цифровая фильтрация }
      prPostSost         = 8; { - Постоянную соcтавляющую }
      prUsredn           = 9; { Усреднение +-5 }
      prViravn           =10; { Выравнивание +-1000 }

         { Дополнительные к стандартным }
      prSpectrFurie      =11; { Спектр по Фурье }
      prEnvelope         =12; { Сигнал Огибающей }
      prPowerBand        =13; { Мощность в полосе }

const MARKER_PERIODS_CALC=20;            // Не более 20 периодов оборотки в расчётах отметчика и гармоник по Гёрцелю





       { Проверяет - есть ли уже такой путь и наименование }
Type TUniceResult = ( urUnice,      { Уникальный }
                      urPathExist,  { Такой путь уже есть }
                      urNameExist   { Такое наименование уже есть }
                    );

{ Для паспортов }
const poNotAllowEdit   = 1; { 1 - нельзя редактировать }
      poFreeFormat     = 2; { 2 - свободный формат (можно подключать .nam) }

{--------------------- Описание настроек на программу -----------------------}


const MaxProgram = 20;
         { К какой программе привязаны замеры }
Type TProgramType = 1..MaxProgram;

Type TControlProgramSet = set of TProgramType;

       { Константы программ }
const ptNone    = 0;
      ptPallada = 1;
      ptAriadna = 2;
      ptCHIPDD  = 3;
      ptDiana   = 4;
      ptVesta   = 5;
      ptTestSK  = 6;
      ptNikta   = 7;
      ptAjax    = 8;
      ptTair    = 9;
      ptAurora  = 10;
      ptBalansSK= 11;
      ptGanimed = 12;


Type PProgramSetupInfo =^TProgramSetupInfo;
     TProgramSetupInfo = array [TProgramType] of record
       ProgramName     : UnicodeString; // Полное имя программы
       ProgramIni      : UnicodeString; // IniFile
       ProgramSection  : UnicodeString; // Section программы в различных Ini
end;


const MaxZamInt = 15000; // Коэф для преобразования отсчётов замера Double -> Int

const MaxPointsWave     = 64*1024*1024;
      MaxPointsSpectrum = 64*1024*400;




// Описание агрегата
const MaxPoint  = 14;              // до 14 точек = 1..14
      MaxAxe    = 3;               // 3 оси = В-П-О = 1-2-3
      MaxOrder  = MaxPoint*MaxAxe; // Теоретически возможное число сигналов в замере для всех программ = 42
      MaxMech   = 6;               // до 6 механизмов на агрегате
      MaxShaft  = 3;                // Максимальное количество разнооборотных валов





{----------------------------------------------------------------------}
{ Структура имен баз и замеров }


{ Наименования Level-ов с падежами и маленькой первой буквой }
Type TPadej = (pdImen,pdRod,pdDat,pdVin,pdTvor,pdPredl,chMnoj); // 6 падежей ед.числа + твор множ. числа
Type TFirstSymbol = (fsUpper,fsLover);


Type PNameSetNode =^TNameSetNode;
     TNameSetNode = record
     FullName   : TName;
     ShortName  : TShortName;
     IsPoint    : boolean;
     Point      ,
     Napr       : integer;
end;



{----------------------------------------------------------------------}

const ProgramIniFile : TMemIniFile = nil; { Ini с настройками программы. ReadOnly }
const UserIniFile : TMemIniFile = nil; { Ini для сохранения настроек пользователя }
var ProgramSetupInfo : TProgramSetupInfo;


const MaxAvailStantionLevel = plMesto; // До 5 уровней-станций
const MaxStationLevel: integer = plStation; // Макс уровень-станций для тек программы

{----------------------------------------------------------------------}

// Формат отчёта
const rmInternal      = 0;
      rmOO            = 1;
{$IFDEF WINDOWS}
      rmWord          = 2;
{$ENDIF}
      rmError         = -1;
      rmAny           = rmInternal;

{ Что печатать }
const ppGrid      = $0001; { Сетку }
      ppPointer   = $0002; { Указатели }
      ppText      = $0004; { Подписи }
      ppSignal    = $0008; { Сам сигнал }
      ppTechParams= $0010; { TParams }
      ppLongNotes = $0020; { LongNotes }




type PReal64ArrayZeroBased = ^TReal64ArrayZeroBased;
     TReal64ArrayZeroBased = array [0..MaxPointsWave-1] of double;
type PReal64ArrayOneBased = ^TReal64ArrayOneBased;
     TReal64ArrayOneBased = array [1..MaxPointsWave] of double;



const MetricSystem: boolean = True;

const CalibrationMode: boolean = False;

// Сортировка замеров в дереве
// False - старые замеры выше
// True - новые замеры выше
const NewMeasurementsFirst: boolean = True;



Const CountNorms=13;
Const RMSNorms: array [0..CountNorms-1] of double = //(0.7, 1.1, 1.8, 2.8, 4.5, 7.1, 11.2, 18.0, 28.0, 45.0);
          (0.18, 0.28, 0.45, 0.71, 1.12, 1.80, 2.80, 4.50, 7.10, 11.2, 18.0, 28.0, 45.0);

// Тип подшипника
Type TBearingType = (btRolling, btSliding);


implementation



initialization
// Критически важные константы. Их менять нельзя
Assert(MaxPoint = 14);
Assert(MaxAxe   = 3);
Assert(MaxOrder = 42);
Assert(MaxMech  = 6);
Assert(MaxShaft = 3);

end.


