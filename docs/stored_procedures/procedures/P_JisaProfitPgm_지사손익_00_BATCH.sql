/*
  -- 지사손익 로직 통합생성...
  -- 작업구분 0:수수료부분, 1:시책부분
  -- IC,Kim
  -- 2016.09.06
*/
CREATE proc [dbo].[P_JisaProfitPgm_지사손익_00_BATCH]
@처리구분  varchar(1) = 'S',
@업적년월  varchar(6) = '',
@지사코드  varchar(10) = '',
@작업사원  varchar(10) = 'ADMIN',
@작업구분  varchar(1) = '1',
@지사지급율  varchar(5)='0',
@지점공제율  varchar(5)='0'
as

  if @작업구분 = '0' 
      exec P_JisaProfitPgm_지사손익_01_수수료부분 @처리구분, @업적년월, @지사코드, @작업사원,@지사지급율,@지점공제율

  if @작업구분 = '1' 
      exec P_JisaProfitPgm_지사손익_02_시책부분 @처리구분, @업적년월, @지사코드, @작업사원,@지사지급율,@지점공제율
 
  if @작업구분 = '2' 
      exec P_JisaProfitPgm_지사손익_03_손익부분 @처리구분, @업적년월, @지사코드, @작업사원
