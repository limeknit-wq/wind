-- =============================================
-- Author:		오종민
-- Create date: 2017.09.27
-- Description:	
 
-- exec P_SawonFPCodeList_사용인코드현황_조회 '0000000340','','','20000101',N'20190929', N''

--  P_SawonFPCodeList_사용인코드현황_조회_KIC '0000000006',N'신코드',N'',N'20000101',N'20170929',NULL
/*
  사용인코드현황 조회 정리
  1. 위촉/해촉의 기준은 사원마스터 기준
  2. 신코드/구코드는 사용인코드의 말소일자 기준
  3. 기간은... 위촉으로 하면 위촉기간, 해촉으로하면 해촉구간

  ==> P_SawonFPCodeList_사용인코드현황_조회_KIC
*/
--수정 : 2018/10/29 김진영 카디프생명 추가
-- =============================================
create PROCEDURE [dbo].[P_SawonFPCodeList_사용인코드현황_조회_20200610_bak](
	@점포코드		varchar(10)	= ''
	--, @코드구분		varchar(10)	= ''  -- 신코드, 구코드
	, @위해촉구분	varchar(10)	= ''
	, @일자구분     varchar(15) = '' -- 위촉일자,해촉일자
    , @위촉시작일자	varchar(8)	= ''
	, @위촉종료일자	varchar(8)	= ''
	, @사원코드		varchar(10)	= ''
	, @재직구분		varchar(10)	= ''
	, @사용인코드	varchar(20)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select  @사원코드 = isnull(@사원코드,'')
	
	-- drop table #tmp_사용인코드
	create table #tmp_사용인코드(
	NO_EMP             varchar(10),
	NM_KORNAME         varchar(50),
	NM_BUSINESS        varchar(50), -- 사업단
	NM_REGION          varchar(50), -- 본부
	NM_DIVISION        varchar(50), -- 지점
	NM_BRANCH		   varchar(50), -- 센터
	NM_TEAM			   varchar(50), -- 팀
	입사일자           varchar(10),
	위촉일자           varchar(10),
	해촉일자           varchar(10),
	퇴직일자           varchar(10),
	재직구분명         varchar(30),
	NM_JOBRES          varchar(30),
	순서               numeric(18,0),
	주민번호           varchar(20),
	이메일	           varchar(100),
	대표원수사         varchar(10),
    대표원수사_손보    varchar(10),

	ISR101_CODE        varchar(50),
	ISR102_CODE		   varchar(50),
	ISR103_CODE		   varchar(50),
	ISR104_CODE		   varchar(50),
	ISR105_CODE		   varchar(50),
	ISR106_CODE		   varchar(50),
	ISR107_CODE		   varchar(50),
	ISR108_CODE		   varchar(50),
	ISR109_CODE		   varchar(50),
	ISR110_CODE		   varchar(50),
	ISR111_CODE		   varchar(50),
	ISR112_CODE		   varchar(50),
	ISR113_CODE		   varchar(50),
	ISR114_CODE		   varchar(50),
	ISR115_CODE		   varchar(50),
	ISR116_CODE		   varchar(50),
	ISR117_CODE		   varchar(50),
	ISR118_CODE		   varchar(50),
	ISR119_CODE		   varchar(50),
	ISR120_CODE		   varchar(50),
	ISR121_CODE		   varchar(50),
	ISR122_CODE		   varchar(50),
	ISR124_CODE		   varchar(50), --카디프생명
	ISR125_CODE		   varchar(50), --휴먼라이프

	ISR201_CODE		   varchar(50),
	ISR202_CODE		   varchar(50),
	ISR203_CODE		   varchar(50),
	ISR204_CODE		   varchar(50),
	ISR205_CODE		   varchar(50),
	ISR206_CODE		   varchar(50),
	ISR207_CODE		   varchar(50),
	ISR208_CODE		   varchar(50),
	ISR209_CODE		   varchar(50),
	ISR210_CODE		   varchar(50),
	ISR211_CODE		   varchar(50),
	ISR212_CODE		   varchar(50),
	
	ISR213_CODE		   varchar(50)
	)
	 
	 if (@위해촉구분 = '') BEGIN
		 insert into #tmp_사용인코드
          select	a.사원코드 ,b.사원명,  isnull(b.사업단명,'') 사업단,isnull(b.본부명,'') 본부, isnull(b.지점명,'') 지사, isnull(b.센터명,'') 지점, isnull(b.팀명,'') 팀  
                    , max(b.입사일자) 입사일, max(b.위촉일자) 위촉일, max(b.해촉일자) 해촉일, max(b.퇴직일자) 퇴사일 
                    , max(재직구분명) 재직구분명, max(직책) NM_JOBRES, max(c.순서3) 순서, max(b.주민번호) 주민번호, max(b.이메일) 이메일
					--, max( case when a.대표코드여부 = 'Y' and a.보험사코드 like 'ISR1%' then a.보험사코드 else '' end) 대표보험사
					,'ISR112' as 대표보험사
					, max( case when a.대표코드여부 = 'Y' and a.보험사코드 like 'ISR2%' then a.보험사코드 else '' end) 대표보험사_손보
					, max(case when a.보험사코드 = 'ISR101' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR101_CODE  -- 신코드	 
					, max(case when a.보험사코드 = 'ISR102' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR102_CODE  -- 신코드	 
					, max(case when a.보험사코드 = 'ISR103' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR103_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR104' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR104_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR105' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR105_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR106' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR106_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR107' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR107_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR108' and isnull(a.해촉일자,'')     in ('','99991231') then  
					                           case when isnull(a.사용인코드 , '') = '' then '' else '000'+a.사용인코드 end
										 else '' end)	AS ISR108_CODE  -- 신코드 , 삼성생명	 
					, max(case when a.보험사코드 = 'ISR109' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR109_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR110' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR110_CODE  -- 신코드	 
					, max(case when a.보험사코드 = 'ISR111' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR111_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR112' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR112_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR113' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR113_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR114' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR114_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR115' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR115_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR116' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR116_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR117' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR117_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR118' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR118_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR119' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR119_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR120' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR120_CODE  -- 신코드
					-- 푸르덴셜 
					, max(case when a.보험사코드 = 'ISR121' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR121_CODE  -- 신코드					
					-- IBK연금 
					, max(case when a.보험사코드 = 'ISR122' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR122_CODE  -- 신코드
					-- 카디프생명 
					, max(case when a.보험사코드 = 'ISR124' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR124_CODE  -- 신코드
					-- 휴먼라이프 
					, max(case when a.보험사코드 = 'ISR125' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR125_CODE  -- 신코드
					 
			    --//// 손보사 
					, max(case when a.보험사코드 = 'ISR201' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR201_CODE   
					, max(case when a.보험사코드 = 'ISR202' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR202_CODE  
					, max(case when a.보험사코드 = 'ISR203' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR203_CODE  
					, max(case when a.보험사코드 = 'ISR204' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR204_CODE  
					, max(case when a.보험사코드 = 'ISR205' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR205_CODE  
					, max(case when a.보험사코드 = 'ISR206' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR206_CODE  
					, max(case when a.보험사코드 = 'ISR207' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR207_CODE  
					, max(case when a.보험사코드 = 'ISR208' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR208_CODE  
					, max(case when a.보험사코드 = 'ISR209' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR209_CODE  
					, max(case when a.보험사코드 = 'ISR210' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR210_CODE   
					, max(case when a.보험사코드 = 'ISR211' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR211_CODE  
					, max(case when a.보험사코드 = 'ISR212' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR212_CODE 
					, max(case when a.보험사코드 = 'ISR213' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR213_CODE --처브

		--	into #tmp_사용인코드   -- drop table #tmp_사용인코드
			from	사원_사용인코드 as a with (nolock ) --index= idx_사원_사용인코드_정산점포코드_위촉일자_include )
					inner join 사원마스터v as b (nolock) on a.사원코드 = b.사원코드
					inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드  
			where   (case when @일자구분 = '해촉일자' then b.해촉일자 else b.위촉일자 end) between @위촉시작일자 and @위촉종료일자
			--and		(case when isnull(a.해촉일자, '') = '' then '99991231' else a.해촉일자 end) > '20170930' --@기준일자
			--and		(case when isnull(b.퇴직여부, 'F') = 'F' then '99991231' else b.퇴직일자 end) > '20170930' --@기준일자
			  and    ( case when @사원코드='' then '1' else a.사원코드 end) = case when @사원코드='' then '1' else @사원코드  end 
			  and    ( case when ISNULL(@사용인코드,'')='' then '1' else a.사용인코드 end) LIKE case when ISNULL(@사용인코드,'')='' then '1' else @사용인코드+'%'  end 
			group by a.사원코드,b.사원명, isnull(b.사업단명,'') , isnull(b.본부명,'') , isnull(b.지점명,'') , isnull(b.센터명,''), isnull(b.팀명,'')

	 END
	 else if (@위해촉구분 = 'F') --위촉시
	      insert into #tmp_사용인코드
          select	a.사원코드 ,b.사원명,  isnull(b.사업단명,'') 사업단,isnull(b.본부명,'') 본부, isnull(b.지점명,'') 지사, isnull(b.센터명,'') 지점, isnull(b.팀명,'') 팀  
                    , max(b.입사일자) 입사일, max(b.위촉일자) 위촉일, max(b.해촉일자) 해촉일, max(b.퇴직일자) 퇴사일 
                    , max(재직구분명) 재직구분명, max(직책) NM_JOBRES, max(c.순서3) 순서, max(b.주민번호) 주민번호, max(b.이메일) 이메일
					--, max( case when a.대표코드여부 = 'Y' and a.보험사코드 like 'ISR1%' then a.보험사코드 else '' end) 대표보험사
					,'ISR112' as 대표보험사
					, max( case when a.대표코드여부 = 'Y' and a.보험사코드 like 'ISR2%' then a.보험사코드 else '' end) 대표보험사_손보
					, max(case when a.보험사코드 = 'ISR101' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR101_CODE  -- 신코드	 
					, max(case when a.보험사코드 = 'ISR102' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR102_CODE  -- 신코드	 
					, max(case when a.보험사코드 = 'ISR103' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR103_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR104' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR104_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR105' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR105_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR106' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR106_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR107' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR107_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR108' and isnull(a.해촉일자,'')     in ('','99991231') then  
					                           case when isnull(a.사용인코드 , '') = '' then '' else '000'+a.사용인코드 end
										 else '' end)	AS ISR108_CODE  -- 신코드 , 삼성생명	 
					, max(case when a.보험사코드 = 'ISR109' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR109_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR110' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR110_CODE  -- 신코드	 
					, max(case when a.보험사코드 = 'ISR111' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR111_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR112' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR112_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR113' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR113_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR114' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR114_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR115' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR115_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR116' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR116_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR117' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR117_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR118' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR118_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR119' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR119_CODE  -- 신코드 
					, max(case when a.보험사코드 = 'ISR120' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR120_CODE  -- 신코드
					-- 푸르덴셜 
					, max(case when a.보험사코드 = 'ISR121' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR121_CODE  -- 신코드					
					-- IBK연금 
					, max(case when a.보험사코드 = 'ISR122' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR122_CODE  -- 신코드
					-- 카디프생명 
					, max(case when a.보험사코드 = 'ISR124' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR124_CODE  -- 신코드
					-- 휴먼라이프 
					, max(case when a.보험사코드 = 'ISR125' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR125_CODE  -- 신코드
					 
			    --//// 손보사 
					, max(case when a.보험사코드 = 'ISR201' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR201_CODE   
					, max(case when a.보험사코드 = 'ISR202' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR202_CODE  
					, max(case when a.보험사코드 = 'ISR203' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR203_CODE  
					, max(case when a.보험사코드 = 'ISR204' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR204_CODE  
					, max(case when a.보험사코드 = 'ISR205' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR205_CODE  
					, max(case when a.보험사코드 = 'ISR206' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR206_CODE  
					, max(case when a.보험사코드 = 'ISR207' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR207_CODE  
					, max(case when a.보험사코드 = 'ISR208' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR208_CODE  
					, max(case when a.보험사코드 = 'ISR209' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR209_CODE  
					, max(case when a.보험사코드 = 'ISR210' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR210_CODE   
					, max(case when a.보험사코드 = 'ISR211' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR211_CODE  
					, max(case when a.보험사코드 = 'ISR212' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR212_CODE 
					, max(case when a.보험사코드 = 'ISR213' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR213_CODE --처브


		--	into #tmp_사용인코드   -- drop table #tmp_사용인코드
			from	사원_사용인코드 as a with (nolock ) --index= idx_사원_사용인코드_정산점포코드_위촉일자_include )
					inner join 사원마스터v as b (nolock) on a.사원코드 = b.사원코드
					inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드  
			where   (case when @일자구분 = '해촉일자' then b.해촉일자 else b.위촉일자 end) between @위촉시작일자 and @위촉종료일자
			and convert(varchar(8),getdate(),112) between a.위촉일자 and (case when isnull(a.해촉일자,'') ='' then '99991231' else a.해촉일자 end)    
			--and		(case when isnull(a.해촉일자, '') = '' then '99991231' else a.해촉일자 end) > '20170930' --@기준일자
			--and		(case when isnull(b.퇴직여부, 'F') = 'F' then '99991231' else b.퇴직일자 end) > '20170930' --@기준일자
			  and    ( case when @사원코드='' then '1' else a.사원코드 end) = case when @사원코드='' then '1' else @사원코드  end 
			  and    ( case when ISNULL(@사용인코드,'')='' then '1' else a.사용인코드 end) LIKE case when ISNULL(@사용인코드,'')='' then '1' else @사용인코드+'%'  end 

			group by a.사원코드,b.사원명, isnull(b.사업단명,'') , isnull(b.본부명,'') , isnull(b.지점명,'') , isnull(b.센터명,''), isnull(b.팀명,'')

      else if (@위해촉구분 = 'T')-- 해촉(구코드) -----------------------------------------------------------------------------------------------------------------------
	   
	        insert into #tmp_사용인코드
			select	a.사원코드 ,b.사원명,  isnull(b.사업단명,'') 사업단,isnull(b.본부명,'') 본부, isnull(b.지점명,'') 지사, isnull(b.센터명,'') 지점, isnull(b.팀명,'') 팀  
            , max(b.입사일자) 입사일, max(b.위촉일자) 위촉일, max(b.해촉일자) 해촉일, max(b.퇴직일자) 퇴사일 
            , max(재직구분명) 재직구분명, max(직책) NM_JOBRES, max(c.순서3) 순서, max(b.주민번호) 주민번호, max(b.이메일) 이메일
			--, max( case when a.대표코드여부 = 'Y' and a.보험사코드 like 'ISR1%' then a.보험사코드 else '' end) 대표보험사
			,'ISR112' as 대표보험사
			, max( case when a.대표코드여부 = 'Y' and a.보험사코드 like 'ISR2%' then a.보험사코드 else '' end) 대표보험사_손보 
			, max(case when a.보험사코드 = 'ISR101' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR101_CODE  	 
			, max(case when a.보험사코드 = 'ISR102' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR102_CODE  	 
			, max(case when a.보험사코드 = 'ISR103' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR103_CODE  
			, max(case when a.보험사코드 = 'ISR104' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR104_CODE  
			, max(case when a.보험사코드 = 'ISR105' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR105_CODE  
			, max(case when a.보험사코드 = 'ISR106' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR106_CODE  
			, max(case when a.보험사코드 = 'ISR107' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR107_CODE  
			, max(case when a.보험사코드 = 'ISR108' and isnull(a.해촉일자,'')  not in ('','99991231') then
					                        case when isnull(a.사용인코드 , '') = '' then '' else '000'+a.사용인코드 end
					                else '' end)	AS ISR108_CODE   -- 삼성생명 	 
			, max(case when a.보험사코드 = 'ISR109' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR109_CODE  
			, max(case when a.보험사코드 = 'ISR110' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR110_CODE  	 
			, max(case when a.보험사코드 = 'ISR111' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR111_CODE  
			, max(case when a.보험사코드 = 'ISR112' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR112_CODE  
			, max(case when a.보험사코드 = 'ISR113' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR113_CODE  
			, max(case when a.보험사코드 = 'ISR114' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR114_CODE  
			, max(case when a.보험사코드 = 'ISR115' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR115_CODE  
			, max(case when a.보험사코드 = 'ISR116' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR116_CODE  
			, max(case when a.보험사코드 = 'ISR117' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR117_CODE  
			, max(case when a.보험사코드 = 'ISR118' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR118_CODE  
			, max(case when a.보험사코드 = 'ISR119' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR119_CODE  
			, max(case when a.보험사코드 = 'ISR120' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR120_CODE  
			-- 푸르덴셜 
			, max(case when a.보험사코드 = 'ISR121' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR121_CODE  					
			-- IBK연금 
			, max(case when a.보험사코드 = 'ISR122' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR122_CODE
			-- 카디프생명 
			, max(case when a.보험사코드 = 'ISR124' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR124_CODE  -- 
			-- 휴먼라이프 
			, max(case when a.보험사코드 = 'ISR125' and isnull(a.해촉일자,'')     in ('','99991231') then  a.사용인코드 else '' end)	AS ISR125_CODE  -- 신코드
					 
		--//// 손보사 
			, max(case when a.보험사코드 = 'ISR201' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR201_CODE   
			, max(case when a.보험사코드 = 'ISR202' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR202_CODE  
			, max(case when a.보험사코드 = 'ISR203' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR203_CODE  
			, max(case when a.보험사코드 = 'ISR204' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR204_CODE  
			, max(case when a.보험사코드 = 'ISR205' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR205_CODE  
			, max(case when a.보험사코드 = 'ISR206' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR206_CODE  
			, max(case when a.보험사코드 = 'ISR207' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR207_CODE  
			, max(case when a.보험사코드 = 'ISR208' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR208_CODE  
			, max(case when a.보험사코드 = 'ISR209' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR209_CODE  
			, max(case when a.보험사코드 = 'ISR210' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR210_CODE   
			, max(case when a.보험사코드 = 'ISR211' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR211_CODE  
			, max(case when a.보험사코드 = 'ISR212' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR212_CODE 
			, max(case when a.보험사코드 = 'ISR213' and isnull(a.해촉일자,'')  not in ('','99991231') then  a.사용인코드 else '' end)	AS ISR213_CODE --처브
		
			from	사원_사용인코드 as a with (nolock ) --index= idx_사원_사용인코드_정산점포코드_위촉일자_include )
					inner join 사원마스터v as b (nolock) on a.사원코드 = b.사원코드
					inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드  
			where   (case when @일자구분 = '해촉일자' then b.해촉일자 else b.위촉일자 end) between @위촉시작일자 and @위촉종료일자
			--and		(case when isnull(a.해촉일자, '') = '' then '99991231' else a.해촉일자 end) > '20170930' --@기준일자
			--and		(case when isnull(b.퇴직여부, 'F') = 'F' then '99991231' else b.퇴직일자 end) > '20170930' --@기준일자
			  and  ( case when @사원코드='' then '1' else a.사원코드 end) = case when @사원코드='' then '1' else @사원코드  end -- a.사원코드 like @사원코드+'%' 
			  and    ( case when ISNULL(@사용인코드,'')='' then '1' else a.사용인코드 end) LIKE case when ISNULL(@사용인코드,'')='' then '1' else @사용인코드+'%'  end 
			group by a.사원코드,b.사원명, isnull(b.사업단명,'') , isnull(b.본부명,'') , isnull(b.지점명,'') , isnull(b.센터명,''), isnull(b.팀명,'')

			CREATE NONCLUSTERED INDEX idx_사원집계 on #tmp_사용인코드(NO_EMP,재직구분명,순서);
			 
           -- 삭제처리,  사용인코드가 없는경우...

			delete from #tmp_사용인코드 where 
		   (ISR101_CODE = '' and
			ISR102_CODE = '' and
			ISR103_CODE	= '' and
			ISR104_CODE	= '' and
			ISR105_CODE	= '' and
			ISR106_CODE	= '' and
			ISR107_CODE	= '' and
			ISR108_CODE	= '' and
			ISR109_CODE	= '' and
			ISR110_CODE	= '' and
			ISR111_CODE	= '' and
			ISR112_CODE	= '' and
			ISR113_CODE	= '' and
			ISR114_CODE	= '' and
			ISR115_CODE	= '' and
			ISR116_CODE	= '' and
			ISR117_CODE	= '' and
			ISR118_CODE	= '' and
			ISR119_CODE	= '' and
			ISR120_CODE	= '' and
			ISR121_CODE	= '' and
			ISR122_CODE	= '' and
			ISR124_CODE	= '' and

			ISR201_CODE	= '' and
			ISR202_CODE	= '' and
			ISR203_CODE	= '' and
			ISR204_CODE	= '' and
			ISR205_CODE	= '' and
			ISR206_CODE	= '' and
			ISR207_CODE	= '' and
			ISR208_CODE	= '' and
			ISR209_CODE	= '' and
			ISR210_CODE	= '' and
			ISR211_CODE	= '' and
			ISR212_CODE	= '')  



			if (@재직구분 <> '') begin -- 위해촉 구분 => 01:재직위촉/ 02:퇴직해촉
	
				if(@재직구분 = '01') --재직위촉
				select a.*,(b.휴대폰1+b.휴대폰2+b.휴대폰3) as 휴대폰,isnull(b.현주소우편번호,'') as 현우편번호, isnull(b.현주소1,'')+' '+isnull(현주소2,'') as 주소, 
					c.nm_code as 대표원수사명,
					c2.nm_code as 대표원수사명_손보
				from #tmp_사용인코드 a
				inner join 사원마스터 b(nolock) on a.NO_EMP = b.사원코드 
				left outer join SY_HRCODE c(nolock) on a.대표원수사 = c.CD_CODE and c.CL_CODE = 'IS01'  
				left outer join SY_HRCODE c2(nolock) on a.대표원수사_손보 = c2.CD_CODE and c2.CL_CODE = 'IS01'  
				where a.재직구분명 in ('위촉','재직')
				order by a.순서
			else 
			select a.*,(b.휴대폰1+b.휴대폰2+b.휴대폰3) as 휴대폰,isnull(b.현주소우편번호,'') as 현우편번호, isnull(b.현주소1,'')+' '+isnull(현주소2,'') as 주소,
					c.nm_code as 대표원수사명,
					c2.nm_code as 대표원수사명_손보
				from #tmp_사용인코드 a
				inner join 사원마스터 b(nolock) on a.NO_EMP = b.사원코드 
				left outer join SY_HRCODE c(nolock) on a.대표원수사 = c.CD_CODE and c.CL_CODE = 'IS01'  		 
				left outer join SY_HRCODE c2(nolock) on a.대표원수사_손보 = c2.CD_CODE and c2.CL_CODE = 'IS01'  
				where a.재직구분명 in ('해촉','퇴직')
				order by a.순서
            end
			else  
			    select a.*,(b.휴대폰1+b.휴대폰2+b.휴대폰3) as 휴대폰,isnull(b.현주소우편번호,'') as 현우편번호, isnull(b.현주소1,'')+' '+isnull(현주소2,'') as 주소,
				     c.nm_code as 대표원수사명,
					 c2.nm_code as 대표원수사명_손보
				 from #tmp_사용인코드 a --where 사원코드 ='140757'
				 inner join 사원마스터 b(nolock) on a.NO_EMP = b.사원코드 
				 left outer join SY_HRCODE c(nolock) on a.대표원수사 = c.CD_CODE and c.CL_CODE = 'IS01'    		
				 left outer join SY_HRCODE c2(nolock) on a.대표원수사_손보 = c2.CD_CODE and c2.CL_CODE = 'IS01'  
				order by a.순서

END				  
 
