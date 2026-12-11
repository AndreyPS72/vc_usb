unit LinkLang;

{$MODE DelphiUnicode}
{$CODEPAGE UTF8}
{$H+}

interface
uses LCLTranslator;

resourcestring

      MenuFileCaption            = 'Файл';
      ItemExitCaption            = 'Выход';
      MenuSetupCaption           = 'Настройки';
      ItemInterfaceSetupCaption  = 'Настройки связи';
      ItemInterfaceSaveToFile	 = 'Сохранить в файлы';
      MenuHelpCaption            = 'Помощь';
      ItemContenstCaption        = 'Содержание';
      ItemHelpWorkCaption        = 'Работа с программой';
      BoxPriborParametersCaption = 'Параметры прибора';
      BoxListZamerCaption        = 'Список замеров';
      BtnTestCaption             = 'Установить'+#13+'связь';
      BtnExitCaption             = 'Выход';
      BtnLoadCaption             = 'Считать'+#13+'данные';
      BtnStopCaption             = 'Остановить'+#13+'считывание';
      BtnSaveCaption             = 'Сохранить'+#13+'замеры';
      DirectorySelected		     = 'Выбрана загрузка из файлов. Выбрать USB-порт ?';
      FlashSavedCaption          = 'Все данные сохранены в каталог';
      DirectoryCaption           = 'Каталог';
      BtnLoadHint                = 'Считать выбранные данные';
      BtnStopHint                = 'Прервать считывание';
      BtnSaveHint                = 'Сохранить считанные замеры';
      BtnTestHint                = 'Установить связь с прибором и считать список замеров';
      BtnExitHint                = 'Закончить работу с прибором без сохранения считанных данных';
      MemoParamHint              = 'Параметры подключенного прибора';

      strPriborName                 = 'Наименование прибора';
      PriborSerial               = 'Серийный номер прибора';
      PriborProgVersion          = 'Версия програмного обеспечения';
      PriborLinkVersion          = 'Версия протокола обмена';
      PriborFlash                = 'Размер FLASH';
      PriborEeprom               = 'Размер EEPROM';
      LinkErrorComPort           = 'Прибор не обнаружен ! Проверте правильность выбора COM порта. Проверте, что прибор подключен к компьютеру, включен и установлен в режим разгрузки данных';
      LinkErrorLptPort           = 'Прибор не обнаружен ! Проверте правильность выбора LPT порта. Проверте, что прибор подключен к компьютеру, включен и установлен в режим разгрузки данных';
      LinkErrorNoDevice          = 'Прибор не обнаружен !';
      ErrorOpenComPort           = 'Ошибка при открытии COM порта ! Выбранный COM порт не может быть использован для связи с прибором';
      ErrorOpenLptPort           = 'Ошибка при открытии LPT порта ! Выбранный LPT порт не может быть использован для связи с прибором';
      ErrorOpenPort              = 'Ошибка при открытии порта связи !';
      ErrorVersionUp             = 'Версия протокола обмена %s не поддерживается данной программы.'+#13#10+'Пожалуйста обновите программу';
      ErrorVersionDown           = 'Версия протокола обмена %s не поддерживается данной программы. Пожалуйста обновите версию прошивки прибора или вернитесь к старой версии программы';
      ErrorListTypeData          = 'Неизвестен тип считываемых данных. Считать список замеров невозможно';
      ErrorNoZamer               = 'Нет ни одного замера в приборе !';
      ErrorNoLinkData            = 'Нет данных для считывания';
      DataAlreadyRead            = 'Данные (%d из %d) были уже считаны ! Считать эти данные снова ?';
      DialogClose                = 'Закончить работу со связью ?';
      LinkNoUsb                  = 'Связь с приборами по USB не поддерживается в данной версии программы';
      MainCaption                = 'Связь';
      MainCaptionCom             = 'Связь (Порт:%s, Скорость:%s)';
      MainCaptionLpt             = 'Связь (Порт:%s)';
      MainCaptionUSB             = 'Связь (Порт:USB)';

      ReadingZamerList           = 'Считывание списка замеров...';

      ReadingZamerListNo         = 'Функция считывания списка замеров не подключена для данного прибора';
//      ReadingZamerTime           = 'Время считывания замеров - ';

      ProgramFlash               = 'Програмирование Flash';
      ProgramFlashOk             = 'Flash запрограмирован...';

  MainFuncWait            ='Ждите...';
  MainFuncSearchPribor    =' Поиск прибора ';
  MainFuncLoad            ='Загрузка';
  MainFuncSearchRoute     =' Поиск маршрута ';
  MainFuncLoadRoute       ='Загрузка маршрута';
  MainFuncLoadHeaderRoute ='Загрузка заголовка маршрута...';
  MainFuncLoadDataRoute   ='Загрузка данных маршрута...';


  RouteDownloadStatus               = ' Статус ';
  RouteDownloadErrorProtokol        = 'Данная функция реализована только для приборов Диана-8, Диана-2М,'+#13#10+'Диана-С, Vibro Vision-2, Viana-1, Viana-4 и Вик-3.'+#13#10+'Для того чтобы скачать маршрут выберите соответствующий прибор.';
  RouteDownloadInternalErrorLibrary = 'Внутренняя ошибка библиотеки связи с прибором.';
  RouteDownloadEditNameAgregat      = 'Исправить имя агрегата';
  RouteDownloadPort                 = 'Порт:';
  RouteDownloadPortUSB              = 'USB';
  RouteDownloadPortCOM              = 'COM';
  RouteDownloadPortLPT              = 'LPT';
  RouteDownloadPortEthernet         = 'Ethernet';

  RouteDownloadFormCaption          = 'Выгрузка замеров по маршруту';
  RouteDownloadBtnChangeCantion     = 'Изменить';
  RouteDownloadInterface            = 'Интерфейс';

  RouteUploadErrorLoadEmptyRoute = 'Невозможно загрузить в прибор пустой маршрут';
  RouteUploadSearchPribor        = ' Поиск прибора ';
  RouteUploadErrorProtokol       = 'Данная функция реализована только для приборов Диана-8, Диана2М, Диана-С, Vibro Vision-2 и Вик-3.'+#13#10+'Для того чтобы закачать маршрут выберите соответствующий прибор.';
  RouteUploadLoadCaptionRoute    = ' Загрузка заголовка маршрута ';
  RouteUploadRouteExist          = 'Маршрут с именем "%s" уже существует в приборе.'+#13#10+'Желаете его перезаписать?';
  RouteUploadDeleteRoute         = ' Удаление маршрута ';
  RouteUploadErrorDeleteRoute    = 'Ошибка при удалении маршрута';
  RouteUploadLoadPoint           = ' Загружено точек (%d/%d)';
  RouteUploadErrorLoadPoint      = 'Ошибка при загрузке точки маршрута #%d';
  RouteUploadRouteLoadOk         = 'Маршрут с именем "%s" успешно закачан в прибор';
  RouteUploadErrorStruct         = 'Обнаружена ошибка в маршруте с именем "%s". Пожалуйста исправте ее или пересоздайте маршрут заново.';

  RouteUploadFormCaption         = 'Загрузка маршрута в прибор';

  LinkUtilSignal = 'Сигнал';
  LinkUtilZamer = 'Замер';
  LinkUtilConfig = 'Config';
  LinkUtilStat = 'Статистика';
  LinkUtilImpulse = 'Импульс';
  LinkUtilTrial = 'Испытание';
  LinkUtilPower = 'Ватметрграмма';
  LinkUtilRoute = 'Маршрут';
  LinkUtilRazgon = 'Разгон-выбег';
  LinkUtilDSP = 'DSP';
  LinkUtilImage = 'Картинка';
  LinkUtilZAmerRMS = 'Замер с СКЗ';
  LinkUtilTypeW = 'Мощность';
  LinkUtilTypeI = 'Ток';
  LinkUtilTypeMPT = 'МПТ';
  LinkUtilVoltage = 'Напряжение';
  LinkUtilCurrent = 'Ток';


  LinkUtilDataVibrometer = 'Данные виброметра';
  ErrorInternalStr = 'Внутренняя ошибка программы';
  ErrorOkStr = 'Операция выполнена успешно';
  ErrorLoadHeaderRouteStr = 'Ошибка при загрузке заголовка маршрута';
  ErrorLoadPointRouteStr = 'Ошибка при загрузке точки маршрута';
  ErrorLenNameRouteStr = 'Неправильная длина имени маршрута';
  ErrorInitDbfFileStr = 'Ошибка при инициализации DBF файла';
  ErrorFileRouteStr = 'Ошибка при чтении файла маршрута';
  ErrorRouteCRCStr = 'Ошибка CRC в заголовке маршрута';
  ErrorPointCRCStr = 'Ошибка CRC в заголовке точки маршрута';
  ErrorLoadPointStr = 'Ошибка при считывании данных по точке маршрута';
  ErrorTmpFileRouteStr = 'Не могу найти временный файл маршрута';
  ErrorLenFreqStr = 'Неправильно задано кол-во граничных частот для точки маршрута';
  ErrorValueFreqStr = 'Неправильное задано значение граничной частоты для точки маршрута';
  ErrorSearchPriborStr = 'Прибор не найден';
  ErrorInitPortStr = 'Ошибка при инициализации порта';
  ErrorDataReadStr = 'Ошибка при чтении данных';
  ErrorCreateTmpFileStr = 'Ошибка при создании временного файла';
  ErrorCRCStr = 'Ошибка при расчете контрольной суммы';
  ErrorClearDataStr = 'Ошибка при очистке памяти прибора';
  ErrorPathIniFileStr = 'Не могу найти ini-файл';
  ErrorIOIniFileStr = 'Ошибка ввода/вывода при работе с ini-файлом';
  ErrorDeleteTmpFileStr = 'Ошибка при удалении временного файла';
  ErrorLinkStopingStr = 'Операция остановлена пользователем';
  ErrorSearchRouteStr = 'Маршрут не найден';
  ErrorDeviceNotRespondedStr = 'Прибор не отвечает';
  ErrorDownloadLinkListStr = 'Ошибка при считывании списока замеров';
  ErrorLinkListEmptyStr = 'Список замеров пуст';
  ErrorReadBreakUserStr = 'Считывание прервано пользователем';
  ErrorSecondReadBreakUserStr = 'Повторное считывание отменено пользователем';
  ErrorCreateTempDirStr = 'Ошибка при создании временной папки';
  ErrorCreateTempFileStr = 'Ошибка при создании временного файла';
  ErrorProcessingDataStr = 'Ошибка при обработке данных';
  ErrorFunctionReadingStr = 'Не определена функция для считывания данных';
  ErrorDataAlreadyReadingStr = 'Данные уже считаны';
  ErrorInitDriverLPTStr = 'Ошибка при инициализации драйвера LPT порта';
  ErrorFindDeviceUSBStr = 'Нет прибора, подключенного по USB';
  ErrorInitAddrLPTStr = 'Не могу найти базовый адрес LTP порта';
  ErrorCreateClassStr = 'Ошибка при создании объекта ImportDlg';
  LinkClassAlreadyExistStr = 'Объект ImportDlg уже существует';
  ErrorReadRouteFunctionStr = 'Не определена функция для считывания маршрута';
  ErrorTransRouteFunctionStr = 'Неопределена функция для трансляции маршрута';
  ErrorUnknownStr = 'Неизвестная ошибка';
  ErrorNoLibUSBStr = 'Не найдена библиотека LibUSB';
  ErrorIncorrectLibUSBVersionStr = 'Требуется LibUSB версии 1.0 или выше';

  prDianaStr = 'Диана-2';
  prKorsarStr = 'Корсар';
  prAMTest2Str = 'AMTest2';
  prNiktaStr = 'Никта';
  prR2000Str = 'R2000';
  prTestSKStr = 'Test-SK';
  prTestSKRev2Str = 'Test-SK (v2.0)';
  prVik3Str = 'Вик-Антес';
  prVik3Rev1Str = 'Вик-3';
  prDiana8Str = 'Диана 8';
  prDiana2Rev1Str = 'Диана-2М';
  prDiana2Rev2Str = 'Диана-2М';
  prDiana8Rev1Str = 'Диана-8';
  prR400Str = 'R400 (Кабельный индикатор)';
  prKorsarROSStr = 'Корсар (центровка)';
  prAR700Str = 'AR700';
  prAR700Rev2Str = 'AR700 (v2.0)';
  prDianaSStr = 'Диана С';
  prGanimedStr = 'Ганимед';
  prCLTesterStr = 'CL-Tester';
  prAR200Str = 'AR200';
  prAR100Str = 'AR100';
  prBalansSKStr = 'Баланс-СК2';
  prUltraTestStr = 'UltraTest';
  prViana1Str = 'Viana-1';
  prViana4Str = 'Viana-4';
  prVS3DStr = 'VS-3D';
  prVV2Str = 'Vibro Vision-2';
  prDPKStr = 'ДПК-Вибро';
  prViana2Str = 'Viana-2';
  prUnknownStr = 'Неизвестный прибор';

      LoadDlgCaptionLoading      = 'Загрузка (%d/%d)';
      LoadDlgLabelListOk         = 'Список считан...';
      LoadDlgCaptionSearch       = 'Поиск прибора';
      LoadDlgLabelSearch         = 'Ждите...Идет поиск прибора...';
      LoadDlgLabelWiat           = 'Ждите...';
      LoadDlgCaptionComplete     = 'считан...';
      LoadDlgLabelLoadRoute      = 'Загрузка данных маршрута';
      LoadDlgCaptionPoint        = 'Точка (%d/%d)';
      LoadDlgLoadRoute           = 'Чтение маршрута';
      LoadDlgLoadRoutePoint      = 'Чтение точек маршрута (%d/%d)';

      DateAtStr                      = 'от';
      TimeInStr                      = 'в ';

   ErrorZamerNoSave       = 'Замеры, cчитанные с прибора, не были сохранены в базе данных программы !'+#10+'Желаете сохранить замеры ?';
   ErrorDataRazgon        = 'Ошибка в данных Разгон-Выбега';
   ErrorCreateFileRazgon  = 'Ошибка при создании файла Разгон-Выбег';

    LinkProtokolMarker     = 'отметчик';



    InterfaceSetupDlgCaption   = 'Настройки';
    Page1Caption               = 'Настройки связи';
    Page2Caption               = 'Общие';
    PortGroupCaption           = 'Тип порта';
    ComGroupCaption            = 'COM Порт';
    LptGroupCaption            = 'LPT Порт';
    LabelCountRepeatCaption    = 'Количество повторов';
    LabelIPCaption             = 'IP адрес';

    StrViana1t                 ='Отметчик №%3.3d в %s от %s';
    StrViana1                  ='Замер №%3.3d в %s от %s';
    StrViana4t                 ='Отметчик №%3.3d в %s от %s';
    StrViana4                  ='Канал %1.1d  №%3.3d в %s от %s';
    strVV2t                    ='Отметчик №%3.3d в %s от %s';
    strVV2                     ='Замер    №%3.3d';
    strViana2t                 ='Отметчик №%3.3d в %s от %s [%s, %s]';
    strViana2                  ='Канал %1.1d  №%3.3d в %s от %s [%s, %s]';
    strDPK                     ='Замер №%3.3d в %s от %s';
    strKorsarT                 ='Отметчик №%3.3d в %s от %s';
    strKorsar                  ='Канал %1.1d  №%3.3d в %s от %s';
    StrUFF54t                  ='Отметчик в %s от %s [%s, %s]';
    StrUFF54                   ='%s в %s от %s [%s, %s]';








implementation


end.
