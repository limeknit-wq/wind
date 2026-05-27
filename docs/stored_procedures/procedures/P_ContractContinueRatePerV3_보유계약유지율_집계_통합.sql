
-- P_ContractContinueRatePerV3_보유계약유지율_집계_통합 'A','201804','admin'

CREATE proc P_ContractContinueRatePerV3_보유계약유지율_집계_통합 
@구분           varchar(1)  = 'A',
@업적년월       varchar(6)  = '',
@작업사원코드   varchar(10) = ''
as
 
 set nocount on;

 if @구분 = 'A' begin   -- 조직별 집계
  
	 exec P_ContractContinueRatePerV3_보유계약유지율_조직별_집계 'A1',@업적년월, @작업사원코드   -- 당월, 월납P 기준 등록
     exec P_ContractContinueRatePerV3_보유계약유지율_조직별_집계 'A2',@업적년월, @작업사원코드   -- 당월, 환산P 기준 등록
     exec P_ContractContinueRatePerV3_보유계약유지율_조직별_집계 'A3',@업적년월, @작업사원코드   -- 연체, 월납P 기준 등록
     exec P_ContractContinueRatePerV3_보유계약유지율_조직별_집계 'A4',@업적년월, @작업사원코드   -- 연체, 환산P 기준 등록

 end

