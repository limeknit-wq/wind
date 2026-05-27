
-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author: 김종진
-- Create date: 2016.01.17
-- Description:	메가-아이팜스 (메가웰스로 사업단명 변경됨) M410002

-- exec P_수수료상세_사원_아이팜스 '20200228', '0000000012', '130001'

-- select 비밀번호,* from 사원마스터V where 사원명 like '%이상민%' and 본부코드 = '0000012'

/*
	select	*
	from	사원마스터V as x (nolock)
	where	사업단 = '0000000012'
	and		사원코드 = 'M410038'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료상세_사원_아이팜스_백업_20200317](
	 @마감일자 varchar(8)	= ''
	,@본부코드 varchar(10)	= ''
    ,@등록자   varchar(15)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
	       @시작일자       VARCHAR(8) = ''
	      ,@현재일자       VARCHAR(8) = ''	
	      ,@교육일수       INT  = 0
	      ,@영업마감일	   VARCHAR(10) = ''
	      ,@n6개월이내	   VARCHAR(8) = ''
	      ,@n3개월이내	   VARCHAR(8) = ''
	      ,@업적년월       VARCHAR(6) = ''
	      ,@업적년월말일자 VARCHAR(8) = ''

	set @시작일자 = '20160101';
	set @현재일자 = convert(varchar(8),getdate(),112);

	SET @업적년월     = LEFT(@마감일자,6);
	SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MM,1,@업적년월+'01')),112);

	--마감일자 (6자리: 마감년월) 화면에서 전달함으로... 마감년월 말일자로 설정
	SET @마감일자 = @업적년월말일자;

	set @n6개월이내	= convert(varchar(8),dateadd(mm,-5,@마감일자),112);
	set @n3개월이내	= convert(varchar(8),dateadd(mm,-2,@마감일자),112);

   --*************************** 임시테이블 생성 (시작) ***************************
	create table #임시_사원마스터(
		 사원코드		varchar(10)
	    ,직급코드		varchar(10)
	    ,직급명			varchar(20)
        ,재직구분		varchar(10) 
		,사원구분		varchar(10) 
        ,본부코드		varchar(10)
        ,지사코드		varchar(10) 
        ,지점코드		varchar(10) 
        ,팀코드			varchar(10)
        ,유치사원코드	varchar(15)
		,유치자위촉일자	varchar(10)
		,입사일자		varchar(10)
		,영업개시일		varchar(10)
		,생보위촉일		varchar(10)
		,손보위촉일		varchar(10)

		,출근일수		int default 0
		,교육일수		int default 0
		,근속년수		int default 0
		,입사차월		int default 0
		,유치자입사차월	int default 0

		,신계약성적		numeric(18,0) default 0
		,환수성적		numeric(18,0) default 0
		,부활성적		numeric(18,0) default 0
		,정산성적		numeric(18,0) default 0

		,월납생보보장	numeric(18,0) default 0
		,월납손보보장	numeric(18,0) default 0
		,월납생보저축	numeric(18,0) default 0
		,월납생보연금	numeric(18,0) default 0

		,피유치증원수당	numeric(18,0) default 0
		,피유치증원성적 numeric(18,0) default 0

		,기초활동수당	numeric(18,0) default 0

		,유지율			numeric(18,0) default 0
		,사원유지율		numeric(18,0) default 0
		,모집조정환산 	numeric(18,0) default 0
		,유지조정환산	numeric(18,0) default 0
		,미유지조정환산	numeric(18,0) default 0

		,유지율패널티	numeric(18,0) default 0
	)
	
	create table #임시_계약마스터(
		 증권번호		varchar(50)
		,계약일자		varchar(10)
		,상태변경일자	varchar(10)
		,실적월구분		varchar(10) -- 당월/전월 : 관리자 운영비 계산항목
		,보험사코드		varchar(10)
		,모집사원코드	varchar(15)
		,수금사원코드	varchar(15)
		,유치자코드		varchar(15)
		,보험사구분		varchar(10)
		,계약상태		varchar(10)
		,계약변경상태	varchar(20)
		,계약구분		varchar(15)
		,상품보종		varchar(10)
		,장기근속보종	varchar(10)
		,납입방법		varchar(20)
		,납입기간		int default 0
		,수납상태		varchar(20)
		,상품코드		varchar(30)
		,상품명			varchar(100)
		,월초보험료		numeric(18,0) default 0
		,환산보험료		numeric(18,0) default 0
		,조정환산		numeric(18,0) default 0
		,경과회차		int default 0
		,수납회차		int default 0
		,상품구분		varchar(10)
		,본부코드		varchar(10)
		,지사코드		varchar(10)
		,지점코드		varchar(10)
		,팀코드			varchar(10)

		,팀장코드		varchar(15)
		,지점장코드		varchar(15)
		,본부장코드		varchar(15)

		,최종납입월도	varchar(10)
		,최종납입일자	varchar(10)
		,초회수수료금액	numeric(18,0) default 0
		,유지수수료금액	numeric(18,0) default 0
		,부활수수료금액	numeric(18,0) default 0
		,환수수수료금액	numeric(18,0) default 0

		,장기근속수당	numeric(18,0) default 0
		,초회유지SEQ	int default 0
		,환수SEQ		int default 0

		,팀장수수료금액		numeric(18,0) default 0
		,팀장환수수수료금액	numeric(18,0) default 0
		,팀장부활수수료금액	numeric(18,0) default 0
		,팀장운영비			numeric(18,0) default 0

		,지점장수수료금액		numeric(18,0) default 0
		,지점장환수수수료금액	numeric(18,0) default 0
		,지점장부활수수료금액	numeric(18,0) default 0
		,지점장운영비			numeric(18,0) default 0

		,리크루팅수당	numeric(18,0) default 0
		,수수료보종		varchar(20)
		,선지급구분		varchar(20)

		,일반수입수수료	numeric(18,0) default 0
	)

	CREATE TABLE #임시_수수료상세_사원(
		지급일자	varchar(10) NOT NULL,
		사원코드	varchar(15) NOT NULL,
		본부코드	varchar(15) NOT NULL,
		지사코드	varchar(15) NOT NULL,
		지점코드	varchar(15) NOT NULL,
		팀코드		varchar(15) NOT NULL,
		수수료명	varchar(30) NOT NULL,
		제휴사		varchar(50) NOT NULL DEFAULT (''),
		증권번호	varchar(50) NOT NULL,
		회차		int NOT NULL,
		수수료구분	varchar(20) NOT NULL,
		지급구분		varchar(20) NOT NULL,
		수수료집계구분	varchar(10) NOT NULL,
		상품종류		varchar(50) NULL,
		상품명			varchar(200) NULL,
		납입보험료		numeric(18, 0) NULL,
		환산보험료		numeric(18, 0) NULL,
		지급율			numeric(5, 2) NULL,
		지급액			numeric(18, 0) NULL,
		기지급일		varchar(10) NULL DEFAULT (''),
		마감구분		varchar(20) NULL,
		수금사원코드	varchar(20) NULL,
		수수료구분명	varchar(20) NULL,
		계약일자		varchar(10) NULL,
		상품보종		varchar(20) NULL,
		정산월초		numeric(18, 0) default 0,		
		비고			varchar(200) NULL,
		납입방법		varchar(20)		
	) 
   --*************************** 임시테이블 생성 (끝) ***************************


-- Step 1. 사원마스터 -------------------------------------------------------------------------------------------------------------------------------

	insert into #임시_사원마스터(
			사원코드,직급코드,직급명,재직구분,본부코드,지사코드,지점코드,팀코드,유치사원코드
			,입사일자,영업개시일,입사차월,유치자위촉일자,생보위촉일,손보위촉일,사원구분
	)
	select  x.사원코드,x.직급코드_NEW,x.직급명_NEW,x.재직구분명 AS 재직구분
	        ,x.사업단 AS 본부코드,x.본부 AS 지사코드,x.지점 AS 지점코드,x.센터 AS 팀코드
			,x.유치자코드,x.입사일자
			,case when isnull(x.위촉일자,'')='' then '' else x.위촉일자 end
			,case when isnull(x.위촉일자,'')='' then 0
				  else (case when datediff(mm,위촉일자,@마감일자)= 0 then 1 else datediff(mm,위촉일자,@마감일자)+1 end)
			 end
			,isnull((select 위촉일자 from 사원마스터 (nolock) where 사원코드 = x.유치자코드),'') as 유치자위촉일자
			,'' AS 생보사등록일, '' AS 손보사등록일   --사용하지 않는 칼럼임
			,x.사원구분명 AS 사원구분
	from	사원마스터V as x (nolock)
	where	사업단 = @본부코드


/* 2017.11.23 이상민소장 요청사항
	update	a
	set		사원유지율 = (b.유지조정환산 / b.모집조정환산) * 100
			,모집조정환산 = b.모집조정환산
			,유지조정환산 = b.유지조정환산
			,미유지조정환산 = b.미유지조정환산
	from	#임시_사원마스터 as a
	join	(select	사원코드,sum(모집조정환산) as 모집조정환산 ,sum(유지조정환산) as 유지조정환산 ,sum(미유지조정환산) as 미유지조정환산
			 from	유지율_IQA (nolock)
			 where	마감일자 = @마감일자
			 and	본부코드 = @본부코드
			 and	사원코드 <> ''
			 group by 사원코드) as b
	on	a.사원코드 = b.사원코드

	update	a
	set		유지율 = (b.유지조정환산 / b.모집조정환산) * 100
	from	#임시_사원마스터 as a
	join	(select	본부코드,지사코드,지점코드,sum(모집조정환산) as 모집조정환산 ,sum(유지조정환산) as 유지조정환산
			from	유지율_IQA (nolock)
			where	마감일자 = @마감일자
			and		본부코드 = @본부코드
			and		지사코드 <> ''
			and		지점코드 <> ''
			and		팀코드 = ''
			and		보험사코드 = '' 
			and		사원코드 = ''
			group by 본부코드,지사코드,지점코드) as b
	on a.본부코드 = b.본부코드
	and a.지사코드 = b.지사코드
	and a.지점코드 = b.지점코드
	where a.직급명 = '지점장'

	update	a
	set		유지율 = (b.유지조정환산 / b.모집조정환산) * 100
	from	#임시_사원마스터 as a
	join	(select	본부코드,지사코드,지점코드,팀코드, sum(모집조정환산) as 모집조정환산 ,sum(유지조정환산) as 유지조정환산
			from	유지율_IQA (nolock)
			where	마감일자 = @마감일자
			and		본부코드 = @본부코드
			and		지사코드 <> ''
			and		지점코드 <> ''
			and		팀코드 <> ''
			and		보험사코드 = '' 
			and		사원코드 = ''
			group by 본부코드,지사코드,지점코드,팀코드) as b
	on a.본부코드 = b.본부코드
	and a.지사코드 = b.지사코드
	and a.지점코드 = b.지점코드
	and a.팀코드 = b.팀코드
	where a.직급명 = '팀장'

	update	a
	set		근속년수 = datediff(mm,입사일자,convert(varchar(8),getdate(),112)) / 12
			,유치자입사차월 = case when isnull(유치자위촉일자,'') <> ''
								   then (case when datediff(mm,유치자위촉일자,@마감일자)= 0 then 1 else datediff(mm,유치자위촉일자,@마감일자)+1 end)
								   else 0
							  end
	from	#임시_사원마스터 as a

	select	사원코드
			,sum(case when 출근구분 = 'O' then 1 
					  when 출근구분 = 'L' then 0.5
					  else 0
				 end) as 출근일수
			,sum(case when 교육구분 = 'O' then 1
					  when 교육구분 = 'L' then 0.5
					  else 0
				 end) as 교육일수
	into	#tmo사원출근
	from	사원출근교육정보 (nolock)
	where	left(영업일,6) = left(@마감일자,6)
	and		본부코드 = @본부코드
	group by 사원코드

	update	a
	set		출근일수 = b.출근일수
			,교육일수 = b.교육일수
	from	#임시_사원마스터 as a
			inner join #tmo사원출근 as b on a.사원코드 = b.사원코드

			select * from 공용코드 where 대표코드 = '00290'

*/ 

-- 181011 보험구분 추가, 분급=분급, 그외=선지급 으로 처리용
	select	a.사원코드,a.보험시작일 AS 시작일자,a.보험종료일 AS 종료일자,a.적립금한도,a.가입금액, isnull(c.NM_CODE,'') AS 보험구분
	into	#tmp사원보증
	from	사원_FP입보관리 as a (nolock)
	inner join 
			사원마스터V as b  (nolock)
	on		a.사원코드 = b.사원코드 
	
	left outer join SY_HRCODE as c (nolock) on a.가입방식 = c.CD_CODE and c.CL_CODE = 'IS85'  --left outer join 공용코드 as c (nolock) on a.보증보험구분 = c.상세코드 and c.대표코드 = '00290'
	where	b.사업단 = @본부코드

/* 2017.11.23 이상민소장 요청사항
	-- 유지율패널티 계산
	update	a
	set		유지율패널티 = case when 사원유지율 < 65 then 미유지조정환산 * 0.03
								when (사원유지율 >= 65 and 사원유지율 < 75) then 미유지조정환산 * 0.02
								when (사원유지율 >= 75 and 사원유지율 < 85) then 미유지조정환산 * 0.01
								else 0
						   end
	from	#임시_사원마스터 as a
	where	(사원유지율 > 0 and 사원유지율 < 85)
*/

-- Step 2. 계약데이터-------------------------------------------------------------------------------------------------------------------------------
	insert into #임시_계약마스터(
		 증권번호,계약일자,보험사코드,모집사원코드,수금사원코드,보험사구분,계약상태,상품보종,납입방법,상품명
		,월초보험료,환산보험료,경과회차,수납회차,본부코드,지사코드,지점코드,팀코드,수납상태,계약구분,납입기간
	)
	select	a.증권번호,a.계약일자,a.보험사,a.수금사원,a.수금사원
	        ,(CASE WHEN LEFT(a.보험사,4) = 'ISR1' THEN '생보' ELSE '손보' END) AS 보험사구분
			,a.계약구분,a.상품종류,a.납입방법,a.상품명
			,a.보험료,a.환산보험료
			,(case	when datediff(mm, a.계약일자, @마감일자) = 0 then 1 else datediff(mm, a.계약일자, @마감일자) +1 end) as 경과회차
			,a.분급회차 as 수납회차
			,b.본부코드,b.지사코드,b.지점코드,b.팀코드
			,a.수납구분 ,a.수수료직급,a.납기
	from	수수료계약업로드 as a (nolock) 
	inner join #임시_사원마스터 as b on a.수금사원 = b.사원코드	
	where	a.적용월 = left(@마감일자,6)
	and		a.지급구분 = @본부코드

	-- 수납구분 
	update	a
	set		수납상태 = case when (경과회차 <= 수납회차) then '응당' else '연체' end 
	from	#임시_계약마스터 as a

	-- 상품보종 : 일반 -> 수입수수료에서 데이터 조회
	update	a
	set		일반수입수수료 = (select sum(초회수수료+유지수수료)
							  from	 Pay_증권번호별수수료 (nolock) 
							  where	 본부코드 = @본부코드
							  and	 업적년월 = @업적년월 
							  and	 증권번호 = replace(a.증권번호,'-','')
							  and	 제휴사 = a.보험사코드)
	from	#임시_계약마스터 as a
	where	계약구분 = '일반'	

	-- 계약별 조직생성
	update	a
	set		본부코드	= b.본부코드
			,지사코드	= b.지사코드
			,지점코드	= b.지점코드
			,팀코드		= b.팀코드
	from	#임시_계약마스터 as a
	inner join #임시_사원마스터 as b on a.수금사원코드 = b.사원코드

	update	a 
	set		팀장코드	= b.사원코드
	from	#임시_계약마스터 as a
	inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드
	and a.지사코드	= b.지사코드
	and a.지점코드	= b.지점코드
	and a.팀코드	= b.팀코드
	and b.직급명	= '팀장'

	update	a
	set		지점장코드	= b.사원코드
	from	#임시_계약마스터 as a
	inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드
	and a.지사코드	= b.지사코드
	and a.지점코드	= b.지점코드
	and b.직급명 = '지점장'

	update	a
	set		본부장코드	= b.사원코드
	from	#임시_계약마스터 as a
	inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드
	and a.지사코드	= b.지사코드
	and b.직급명 = '본부장'

	-- 수금사원의 유치자코드
	update	x
	set		유치자코드 = y.유치사원코드
	from	#임시_계약마스터 as x
	inner join #임시_사원마스터 as y on x.수금사원코드 = y.사원코드
	where	y.재직구분 not in('퇴사','해촉')

	-- 선지급/분급정의  181011 수정
	update	a
	set		선지급구분 = case when b.보험구분 = '분급'	
							  then '분급'
							  else '선지급'
						 end
	from	#임시_계약마스터 as a
	left outer join #tmp사원보증 as b on a.계약일자 between b.시작일자 and b.종료일자 and a.수금사원코드 = b.사원코드

	-- 상품보종 정의 
	update	a
	set		수수료보종 = case when a.보험사구분 = '생보'
							  then isnull((select TOP 1 LTRIM(RTRIM(STR_RELATION2))    --구분2 
							                 from SY_HRCODE (NOLOCK)
											where CL_CODE = 'IS22' and LTRIM(RTRIM(STR_RELATION6)) = '생보' and LTRIM(RTRIM(STR_RELATION5)) = a.상품보종),'보장')
							  else (case when 상품보종 in('보장','재물성') then '보장'
										 when 상품보종 in('연금성','저축성') then '저축'
										 else '보장'
							        end)
						 end
	from	#임시_계약마스터 as a

	-- 생보-장기근속보종 
	--set		장기근속보종 = isnull((select 구분3 from 공용코드 where 대표코드 = '07001' and 구분1 = '생보' and 구분4 = a.상품보종),'보장')
	update	a
	set		장기근속보종 = isnull((select TOP 1 LTRIM(RTRIM(STR_RELATION3))    --구분3 
	                                from SY_HRCODE (NOLOCK) 
								    where CL_CODE = 'IS22' and LTRIM(RTRIM(STR_RELATION6)) = '생보' and LTRIM(RTRIM(STR_RELATION5)) = a.상품보종),'보장')
	from	#임시_계약마스터 as a
	where	a.보험사구분 = '생보'

	-- 조정환산 정의
	-- 환산율 200% 초과 계산 건 먼저
	update	a
	set		조정환산 = case when (납입기간 >= 20 and 상품보종 = '보장') then (case when (환산보험료/월초보험료)*100 > 200 then 월초보험료 * 2 else 0 end)
							when (납입기간 >= 10 and 상품보종 in('저축','연금')) then (case when (환산보험료/월초보험료)*100 > 100 then 월초보험료 * 1 else 0 end)
							else 0
					   end 	
	from	#임시_계약마스터 as a
	where	a.보험사구분 = '생보'

	update	a
	set		조정환산 = case when (상품보종 = '보장') then (case when (환산보험료/월초보험료)*100 > 200 then 월초보험료 * 2 else 0 end)
							else 0
					   end 	
	from	#임시_계약마스터 as a
	where	a.보험사구분 = '손보'

	-- 환산율 200% 미만 계산
	update	a
	set		조정환산 = case when 보험사코드 in('00001','00014','00015','00004','00009') 
							then isnull(dbo.f_지급_조정환산(계약일자,본부코드,지사코드,지점코드,보험사구분,보험사코드,수수료보종,상품코드,상품명,납입방법,환산보험료,월초보험료),0)
							else (case when 보험사코드 = '00003' then 환산보험료 / 3 --동부생명
							           when 보험사코드 = '00033' then 환산보험료 / 4 --농협손보
									   else 환산보험료
								  end)	
					   end
	from	#임시_계약마스터 as a
	where	조정환산 = 0

	-- 사원별 정산성적집계  
	update	a
	set		신계약성적	=	(select sum(조정환산) 
							 from	#임시_계약마스터 
							 where	수납회차 = 1 --경과회차 = 1 
							 and	계약구분 not in('일반','자동차') 
							 and	계약상태 = '정상'
							 and	수금사원코드 = a.사원코드)
			,환수성적	=	(select sum(조정환산) 
							 from	#임시_계약마스터 
							 where	납입방법 <> '일시납'
							 and	계약구분 not in('일반','자동차') 
							 and	계약상태 not in('정상','부활')
							 and	수금사원코드 = a.사원코드)
			,부활성적	=	(select sum(조정환산) 
							 from	#임시_계약마스터 
							 where	납입방법 <> '일시납'
							 and	계약구분 not in('일반','자동차') 
							 and	계약상태 = '부활'
							 and	수금사원코드 = a.사원코드)
	from	#임시_사원마스터 as a

	update	a
	set		정산성적 = isnull(신계약성적,0) + isnull(부활성적,0) - isnull(ABS(환수성적),0)

			,월납생보보장 = (select sum(월초보험료)
							 from #임시_계약마스터 
							 where 수납회차 = 1 and 계약상태 = '정상' and 보험사구분 = '생보' and 납입기간 >= 20 and 상품보종 = '보장'
							 and 수금사원코드 = a.사원코드) 

			,월납손보보장 = (select sum(월초보험료)
							 from #임시_계약마스터 where 수납회차 = 1 and 계약상태 = '정상' and 보험사구분 = '손보' and 상품보종 = '보장'
							 and 수금사원코드 = a.사원코드)

			,월납생보저축 = (select sum(월초보험료)
							 from #임시_계약마스터 where 수납회차 = 1 and 계약상태 = '정상' and 보험사구분 = '생보' and 납입기간 >= 10 and 상품보종 = '저축'
							 and 수금사원코드 = a.사원코드)

			,월납생보연금 = (select sum(월초보험료)
							 from #임시_계약마스터 where 수납회차 = 1 and 계약상태 = '정상' and 보험사구분 = '생보' and 납입기간 >= 10 and 상품보종 = '연금'
							 and 수금사원코드 = a.사원코드)
	from	#임시_사원마스터 as a


	-- 성적 처리 
	if exists(select 'X' from 수수료집계_사원정산성적 (NOLOCK) where 업적년월 = left(@마감일자,6))
	begin
		delete a from 수수료집계_사원정산성적 a where 업적년월 = left(@마감일자,6)
	end

	insert into 수수료집계_사원정산성적(
		업적년월,본부코드,지사코드,지점코드,팀코드,사원코드,신계약성적,환수성적,부활성적,정산성적,월납생보인보장성,월납손보인보장성,월납생보연금성,월납생보저축성,성적구분
		,등록자,시스템일자
	)
	select	left(@마감일자,6) ,본부코드,지사코드,지점코드,팀코드
			,사원코드,isnull(신계약성적,0),isnull(환수성적,0),isnull(부활성적,0),정산성적,월납생보보장,월납손보보장,월납생보연금,월납생보저축,'FC'
			,@등록자,GETDATE()
	from	#임시_사원마스터

-- Step 3. 규정정의 ---------------------------------------------------------------------------------------------------------------------------------
	-- ⓐ 수수료규정 - 초회/유지
	update	x 
	set		초회유지SEQ = [dbo].[f_지급_F01_규정정의](계약일자,본부코드,지사코드,지점코드,보험사구분,보험사코드,수수료보종,상품명,납입방법,선지급구분)
	from	#임시_계약마스터 as x
	where	x.계약구분 not in('크루즈','자동차','일반')

	-- ⓑ 환수규정 
	update	x 
	set		환수SEQ = [dbo].[f_지급_F02_환수규정](본부코드,지사코드,지점코드,계약일자,보험사코드,수수료보종,'조정환산')
	from	#임시_계약마스터 as x
	where	x.계약구분 not in('크루즈','자동차','일반')

-- Step 4. FC 수수료 계산 -------------------------------------------------------------------------------------------------------------------------------
	-- ⓐ 초회&유지수수료
	update	x 
	set		x.초회수수료금액 = case when y.사원구분 = '임직원'
									then 환산보험료
									else isnull([dbo].[f_지급_F03_유지수수료금액](초회유지SEQ,환산보험료,월초보험료,수납회차,'응당'),0)
							   end
	from	#임시_계약마스터 as x
	inner join
			#임시_사원마스터 as y 
	on		x.수금사원코드 = y.사원코드 
	where	x.계약상태	= '정상'
	and		x.경과회차	= 1
	and		x.계약구분 not in('크루즈','자동차','일반')

	-- 크루즈 수수료
	update x  set 초회수수료금액 = 300000 from	#임시_계약마스터 as x where x.계약구분 = '크루즈' and x.수납회차 = 1

	-- 자동차수수료
	update	x
	set		초회수수료금액 = isnull(월초보험료 * y.지급율/100.0,0)
	from	#임시_계약마스터 as x
	inner join 지급_자동차수수료규정 as y on x.보험사코드 = y.보험사코드 and x.상품보종 = y.지급구분
	where	x.계약구분 = '자동차'

	update	x
	set		초회수수료금액 = isnull(일반수입수수료 * 80/100.0,0)
	from	#임시_계약마스터 as x
	where	x.계약구분 = '일반'

	-- 유지수수료
	-- 단, 보험사구분이 '손보' 이면서, 수납회차가 2회차 인경우 유지수당 지급안함
	update	x 
	set		x.유지수수료금액 = case when 보험사구분 = '손보'
									then (case when (수납상태='연체' and 수납회차=2) 
									           then 0
											   else isnull([dbo].[f_지급_F03_유지수수료금액](초회유지SEQ,환산보험료,월초보험료,수납회차,수납상태),0)
									      end )
									else isnull([dbo].[f_지급_F03_유지수수료금액](초회유지SEQ,환산보험료,월초보험료,수납회차,수납상태),0)
							   end
	from	#임시_계약마스터 as x
	inner join
			#임시_사원마스터 as y 
	on		x.수금사원코드 = y.사원코드 
	where	x.계약상태	= '정상'
	and		x.경과회차	> 1
	and		x.계약구분 not in('크루즈','자동차','일반')
	and		y.사원구분 <> '임직원'

	-- ⓑ 환수수수료 
	--    시스템적용 이후
	-- 2018.02.05 차용환 대리 요청으로 해당 로직 주석처리.. (2016.11.01이전/이후 구분없이 시스템적용이전 환수로직으로 일괄적용)
	/*
	update	x 
	set		x.환수수수료금액 = isnull([dbo].[f_지급_F04_환수수수료금액](환수SEQ,계약일자,계약상태,보험사코드,증권번호,수금사원코드,0,0,수납회차+1,@마감일자,y.사원구분),0)
	from	#임시_계약마스터 as x
	inner join
			#임시_사원마스터 as y 
	on		x.수금사원코드 = y.사원코드 	
	where	x.계약상태 in('실효','해지','해약','청약철회','품보')
	and		x.계약일자 >= '20161101'
	and		x.계약구분 not in('크루즈','자동차','일반')
	*/

	--    시스템적용 이전
	-- 2018.02.05 차용환 대리 요청으로 해당 로직 주석처리.. (2016.11.01이전/이후 구분없이 시스템적용이전 환수로직으로 일괄적용)
	-- 분급은 환수 없음 18.08.08 이상민과장
	update	x 
	set		x.환수수수료금액 = isnull([dbo].[f_지급_F05_구계약환수금액](환수SEQ,초회유지SEQ,수납회차+1,환산보험료,계약상태,@마감일자),0)
	from	#임시_계약마스터 as x
	where	x.계약상태 in('실효','해지','해약','청약철회','품보', '취소') --취소 구분값 추가 2018.06.01 해당 계약상태값들은 환수 100%로 되도록 적용
	--and		x.계약일자 < '20161101'     	-- 2018.02.05 차용환 대리 요청으로 해당 로직 주석처리.. (2016.11.01이전/이후 구분없이 시스템적용이전 환수로직으로 일괄적용)
	and		x.계약구분 not in('크루즈','자동차','일반')


/* 2017.11.23 이상민소장 

	-- ⓒ 장기근속 수당
	update	x 
	set		x.장기근속수당 = case when x.장기근속보종 in('보장','종신') then (case when (y.근속년수 = 2 and x.납입기간 >= 20) then x.월초보험료*10/100.0
																				   when (y.근속년수 in(3,4) and x.납입기간 >= 20) then x.월초보험료*20/100.0
																				   when (y.근속년수 in(5,6) and x.납입기간 >= 20) then x.월초보험료*30/100.0
																				   when (y.근속년수 in(7,8,9) and x.납입기간 >= 20) then x.월초보험료*40/100.0
																				   when (y.근속년수 >= 10 and x.납입기간 >= 20) then x.월초보험료*50/100.0
																			  end)
	                               when x.장기근속보종 = '연금' then (case when (y.근속년수 = 2 and x.납입기간 >= 10) then x.월초보험료*10/100.0
																	       when (y.근속년수 in(3,4) and x.납입기간 >= 10) then x.월초보험료*15/100.0
																	       when (y.근속년수 in(5,6) and x.납입기간 >= 10) then x.월초보험료*20/100.0
																	       when (y.근속년수 in(7,8,9) and x.납입기간 >= 10) then x.월초보험료*25/100.0
																	       when (y.근속년수 >= 10 and x.납입기간 >= 10) then x.월초보험료*30/100.0
																      end)
								   when x.장기근속보종 = '저축' then (case when (y.근속년수 = 2 and x.납입기간 >= 10) then x.월초보험료*10/100.0
																	       when (y.근속년수 in(3,4) and x.납입기간 >= 10) then x.월초보험료*15/100.0
																	       when (y.근속년수 in(5,6) and x.납입기간 >= 10) then x.월초보험료*20/100.0
																	       when (y.근속년수 in(7,8,9) and x.납입기간 >= 10) then x.월초보험료*20/100.0
																	       when (y.근속년수 >= 10 and x.납입기간 >= 10) then x.월초보험료*20/100.0
																      end)
							 end
	from	#임시_계약마스터 as x
			inner join 
			(select	사원코드,근속년수 from #임시_사원마스터 where (출근일수 >= 15 and 교육일수 >= 15)) as y 
			on x.수금사원코드 = y.사원코드
	where	x.계약상태	= '정상'
	and		x.계약구분 not in('일반','자동차','크루즈') 
	and		x.보험사구분 = '생보'
	and		left(x.계약일자,6) = left(@마감일자,6)

	-- ⓓ 리크루팅 수당
	-- ⓓ-1 증원수당
	-- : 수수료상세_사원 Table 에  사원코드 = 유치자코드 , 수금사원코드 = 피유치자코드 , 수수료명 = 증원수당

	update	a
	set		피유치증원성적 = isnull((select sum(월납생보인보장성+월납손보인보장성)
							         from	수수료집계_사원정산성적
							         where	업적월 between left(a.입사일자,6) and convert(varchar(8),dateadd(mm,5,a.입사일자),112)
							         ),0)
	from	#임시_사원마스터 as a
	where	left(a.입사일자,6) between left(@n6개월이내,6) and left(@마감일자,6)
*/

/*	이상민소장 요청으로 계산안함 / 수기계산처리

	update	a
	set		피유치증원수당 = 2000000
	from	#임시_사원마스터 as a
	where	left(a.입사일자,6) between left(@n6개월이내,6) and left(@마감일자,6)
	and		피유치증원성적 >= 500000

	-- 기지급된 피유치자에 의한 증원수당건 삭제( 0 처리)
	update	a
	set		피유치증원수당 = 0
	from	#임시_사원마스터 as a
			inner join 수수료상세_사원 as b (nolock) on a.사원코드 = b.사원코드
	where	b.수수료명 = '피유치증원수당'
	and		b.지급일자 < @마감일자

*/

-- 2017.11.23 이상민소장 요쳥 리크루팅수당,기초활동수당 계산제외

	-- ⓓ-2 피유치자관리수당(리크루팅수당)
--	update	x
--	set		리크루팅수당 = case when (보험사구분 = '생보' and 상품보종 = '보장') then x.조정환산 * 20/100.0 
--							    when (보험사구분 = '생보' and 상품보종 in('저축','연금')) then x.조정환산 * 10/100.0 
--								when (보험사구분 = '손보' and 상품보종 = '보장') then x.조정환산 * 20/100.0 
--								else 0 
--							end
--	from	#임시_계약마스터 as x
--	where	x.계약상태 = '정상'
--	and		x.계약구분 not in('일반','자동차','크루즈')
--	and		x.유치자코드 <> ''
--	and		left(x.계약일자,6) = left(@마감일자,6)
--	and		x.유치자코드 in(select 사원코드 from #임시_사원마스터 where (출근일수 >= 15 and 교육일수 >= 15)) 	
--
--
--	-- ⓔ 기초활동수당
--	update	a
--	set		기초활동수당 = case when left(@마감일자,6) = left(생보위촉일,6) then 1000000 else 0 end
--	from	#임시_사원마스터 as a
--	where	isnull(생보위촉일,'') <> ''

-- Step 5. 관리자 수수료 계산 -------------------------------------------------------------------------------------------------------------------------------
-- 2017.11.23 이상민소장 : 관리자 수수료 계산제외
/*
	select	y.본부코드,y.지사코드,y.지점코드,y.팀코드
			,sum(x.신계약성적) as 신계약성적
			,sum(x.환수성적) as 환수성적
			,sum(x.부활성적) as 부활성적
			,sum(x.정산성적) as 정산성적
	into	#tmp팀성적
	from	수수료집계_사원정산성적 as x
	inner join #임시_사원마스터 as y on x.사원코드 = y.사원코드 
	where	x.업적월 = left(@마감일자,6)
	and		y.본부코드 <> ''
	and		y.지사코드 <> ''
	and		y.지점코드 <> ''
	and		y.팀코드 <> ''
	group by y.본부코드,y.지사코드,y.지점코드,y.팀코드

	select	y.본부코드,y.지사코드,y.지점코드
			,sum(x.신계약성적) as 신계약성적
			,sum(x.환수성적) as 환수성적
			,sum(x.부활성적) as 부활성적
			,sum(x.정산성적) as 정산성적
	into	#tmp지점성적
	from	수수료집계_사원정산성적 as x
	inner join #임시_사원마스터 as y on x.사원코드 = y.사원코드 
	where	x.업적월 = left(@마감일자,6)
	and		y.본부코드 <> ''
	and		y.지사코드 <> ''
	and		y.지점코드 <> ''
	group by y.본부코드,y.지사코드,y.지점코드


	-- 팀장수수료
	update	x
	set		팀장수수료금액 = case when (보험사구분 = '생보' and 상품보종 = '보장') then x.조정환산 * 20/100.0 
								  when (보험사구분 = '생보' and 상품보종 in('저축','연금')) then x.조정환산 * 10/100.0 
								  when (보험사구분 = '손보' and 상품보종 = '보장') then x.조정환산 * 20/100.0 
								  else 0 
							 end
	from	#임시_계약마스터 as x
	join	#tmp팀성적 as y 
	on		x.본부코드 = y.본부코드 and x.지사코드 = y.지사코드 and x.지점코드 = y.지점코드 and x.팀코드 = y.팀코드
	where	x.계약상태 = '정상'
	and		x.경과회차 = 1 
	and		x.계약구분 not in('일반','자동차','크루즈')
	and		x.수금사원코드 <> x.팀장코드
	and		y.정산성적 >= 2500000

	update	x
	set		팀장수수료금액 = case when (y.유지율 <= 65) then 팀장수수료금액 * 75/100.0
								  when (y.유지율 > 65 and y.유지율 <= 70) then 팀장수수료금액 * 80/100.0
								  when (y.유지율 > 75 and y.유지율 <= 80) then 팀장수수료금액 * 85/100.0
								  when (y.유지율 > 80 and y.유지율 <= 85) then 팀장수수료금액 * 90/100.0
								  when (y.유지율 > 85 ) then 팀장수수료금액 * 95/100.0
								  else 0
	                         end
	from	#임시_계약마스터 as x
	inner join #임시_사원마스터 as y on x.팀장코드 = y.사원코드 
	where	x.팀장수수료금액 <> 0
	and		isnull(y.유지율,0) > 0
	and		(y.출근일수 >= 15 and y.교육일수 >= 15)

	-- 지점장수수료
	update	x
	set		지점장수수료금액 = case when (보험사구분 = '생보' and 상품보종 = '보장') then x.조정환산 * 50/100.0 
								    when (보험사구분 = '생보' and 상품보종 in('저축','연금')) then x.조정환산 * 10/100.0 
								    when (보험사구분 = '손보' and 상품보종 = '보장') then x.조정환산 * 20/100.0 
								    else 0 
							   end
	from	#임시_계약마스터 as x
	inner join	
			#tmp지점성적 as y 
	on		x.본부코드 = y.본부코드 and x.지사코드 = y.지사코드 and x.지점코드 = y.지점코드
	where	x.계약상태 = '정상'
	and		x.경과회차 = 1 
	and		x.계약구분 not in('일반','자동차','크루즈')
	and		x.수금사원코드 <> x.지점장코드
	and		y.정산성적 >= 10000000

	update	x
	set		지점장수수료금액 = case when (y.유지율 <= 65) then 지점장수수료금액 * 75/100.0
								    when (y.유지율 > 65 and y.유지율 <= 70) then 지점장수수료금액 * 80/100.0
								    when (y.유지율 > 75 and y.유지율 <= 80) then 지점장수수료금액 * 85/100.0
								    when (y.유지율 > 80 and y.유지율 <= 85) then 지점장수수료금액 * 90/100.0
								    when (y.유지율 > 85 ) then 지점장수수료금액 * 95/100.0
								    else 0
	                           end
	from	#임시_계약마스터 as x
	inner join	#임시_사원마스터 as y on x.지점장코드 = y.사원코드 
	where	지점장수수료금액 <> 0
	and		isnull(y.유지율,0) > 0

	-- 조직운영비
	-- 지급 보험사 : 손보(동부/현대/KB/한화/MG/롯데)
	-- 응당 인경우만 
	update	x
	set		팀장운영비 = x.월초보험료 * 40/100.0
	from	#임시_계약마스터 as x
	where 	x.팀장코드 <> ''
	and		x.보험사코드 in('00022','00018','00019','00020','00024','00025')
	and		x.납입기간 >= 10
	and		x.수납회차 = 2
	and		x.수납회차 = x.경과회차
	and		x.상품보종 <> '재물성'

	update	x
	set		지점장운영비 = x.월초보험료 * 10/100.0
	from	#임시_계약마스터 as x
	where 	x.지점장코드 <> ''
	and		x.보험사코드 in('00022','00018','00019','00020','00024','00025')
	and		x.납입기간 >= 10
	and		x.수납회차 = 2
	and		x.수납회차 = x.경과회차
	and		x.상품보종 <> '재물성'


	-- 정산성적 저장 *******************************************************************
	insert into 수수료집계_사원정산성적(
		업적월,본부코드,지사코드,지점코드,팀코드,신계약성적,환수성적,부활성적,정산성적,성적구분,등록자
	)
	select	left(@마감일자,6) ,본부코드 ,지사코드 ,지점코드 ,팀코드,신계약성적,환수성적,부활성적,정산성적 ,'조직',@등록자
	from	#tmp팀성적

	insert into 수수료집계_사원정산성적(
		업적월,본부코드,지사코드,지점코드,팀코드,신계약성적,환수성적,부활성적,정산성적,성적구분,등록자
	)
	select	left(@마감일자,6) ,본부코드 ,지사코드 ,지점코드 ,'' ,신계약성적,환수성적,부활성적,정산성적 ,'조직',@등록자
	from	#tmp지점성적
*/

-- ★★★★ Testing
-- 109757300 109848944 109848986 110273598 110461005
-- select * from #임시_사원마스터 where 사원코드 = 'M410038'

--select a.* from #임시_계약마스터 as a where 증권번호 = '320161201824'

-- 5. 계약별 FC 결과 ==================================================================================================
   insert into #임시_수수료상세_사원(
		지급일자,사원코드,본부코드,지사코드,지점코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분
		,상품종류,상품명,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,정산월초,상품보종,납입방법
	)
	select	@마감일자,수금사원코드,본부코드,지사코드,지점코드,팀코드,'초회수수료' as 수수료명,보험사코드,증권번호
			,case when 계약구분 <> '자동차' 
				  then 수납회차
				  else ROW_NUMBER() OVER(ORDER BY 계약일자 DESC)
			 end
			,'FC' as 수수료구분,'지급' as 지급구분
			--※ 동일 증권번호(81763253040000) 중복으로 인하여... 수수료집계구분 칼럼 데이터값 수정함. (※2018.02.01 백성흠)
			--,'환산' as 수수료집계구분
			,'환산'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호 ORDER BY 보험사코드, 증권번호)) AS 수수료집계구분
			,계약구분,상품명,월초보험료,환산보험료,0,초회수수료금액,'Y' as 마감구분,수금사원코드
			,'초회수수료' as 수수료구분명,계약일자,조정환산,상품보종,납입방법
	from	#임시_계약마스터
	where	초회수수료금액 <> 0
	union all
	select	@마감일자,수금사원코드,본부코드,지사코드,지점코드,팀코드,'유지수수료' as 수수료명,보험사코드,증권번호,수납회차,'FC' as 수수료구분,'지급' as 지급구분
			--※ 동일 증권번호(81763253040000) 중복으로 인하여... 수수료집계구분 칼럼 데이터값 수정함. (※2018.02.01 백성흠)
			--,'환산' as 수수료집계구분
			,'환산'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호 ORDER BY 보험사코드, 증권번호)) AS 수수료집계구분
			,계약구분,상품명,월초보험료,환산보험료,0,유지수수료금액,'Y' as 마감구분,수금사원코드
			,'유지수수료' as 수수료구분명,계약일자,조정환산,상품보종,납입방법
	from	#임시_계약마스터
	where	유지수수료금액 <> 0
	union all
	select	@마감일자,수금사원코드,본부코드,지사코드,지점코드,팀코드,'환수수수료' as 수수료명,보험사코드,증권번호,수납회차,'FC' as 수수료구분,'환수' as 지급구분
			--※ 동일 증권번호(81763253040000) 중복으로 인하여... 수수료집계구분 칼럼 데이터값 수정함. (※2018.02.01 백성흠)
			--,'환산' as 수수료집계구분
			,'환산'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호 ORDER BY 보험사코드, 증권번호)) AS 수수료집계구분
			,계약구분,상품명,월초보험료,환산보험료,0,ABS(환수수수료금액)*-1,'Y' as 마감구분,수금사원코드
			,'환수수수료' as 수수료구분명,계약일자,조정환산,상품보종,납입방법
	from	#임시_계약마스터
	where	환수수수료금액 <> 0


--	union all
--	select	@마감일자,수금사원코드,본부코드,지사코드,지점코드,팀코드,'장기근속수당' as 수수료명,보험사코드,증권번호,수납회차,'FC' as 수수료구분,'지급' as 지급구분
--			,'환산' as 수수료집계구분,계약구분,상품명,월초보험료,환산보험료,0,장기근속수당,'Y' as 마감구분,수금사원코드
--			,'장기근속수당' as 수수료구분명,계약일자,조정환산,상품보종,납입방법
--	from	#임시_계약마스터
--	where	장기근속수당 <> 0
--	union all
--	select	@마감일자,유치자코드,본부코드,지사코드,지점코드,팀코드,'리크루팅수당' as 수수료명,보험사코드,증권번호,수납회차,'관리자' as 수수료구분,'지급' as 지급구분
--			,'환산' as 수수료집계구분,계약구분,상품명,월초보험료,환산보험료,0,리크루팅수당,'Y' as 마감구분,수금사원코드
--			,'리크루팅수당' as 수수료구분명,계약일자,조정환산,상품보종,납입방법
--	from	#임시_계약마스터
--	where	리크루팅수당 <> 0
--	union all
--	select	@마감일자,팀장코드,본부코드,지사코드,지점코드,팀코드,'팀관리수당' as 수수료명,보험사코드,증권번호,수납회차,'관리자' as 수수료구분,'지급' as 지급구분
--			,'환산' as 수수료집계구분,계약구분,상품명,월초보험료,환산보험료,0,팀장수수료금액,'Y' as 마감구분,수금사원코드
--			,'팀관리수당' as 수수료구분명,계약일자,조정환산,상품보종,납입방법
--	from	#임시_계약마스터
--	where	팀장수수료금액 <> 0
--	union all
--	select	@마감일자,지점장코드,본부코드,지사코드,지점코드,팀코드,'지점관리수당' as 수수료명,보험사코드,증권번호,수납회차,'관리자' as 수수료구분,'지급' as 지급구분
--			,'환산' as 수수료집계구분,계약구분,상품명,월초보험료,환산보험료,0,지점장수수료금액,'Y' as 마감구분,수금사원코드
--			,'지점관리수당' as 수수료구분명,계약일자,조정환산,상품보종,납입방법
--	from	#임시_계약마스터
--	where	지점장수수료금액 <> 0
--	union all
--	select	@마감일자,팀장코드,본부코드,지사코드,지점코드,팀코드,'팀운영비' as 수수료명,보험사코드,증권번호,수납회차,'관리자' as 수수료구분,'지급' as 지급구분
--			,'환산' as 수수료집계구분,계약구분,상품명,월초보험료,환산보험료,0,팀장운영비,'Y' as 마감구분,수금사원코드
--			,'팀운영비' as 수수료구분명,계약일자,조정환산,상품보종,납입방법
--	from	#임시_계약마스터
--	where	팀장운영비 <> 0
--	union all
--	select	@마감일자,지점장코드,본부코드,지사코드,지점코드,팀코드,'지점운영비' as 수수료명,보험사코드,증권번호,수납회차,'관리자' as 수수료구분,'지급' as 지급구분
--			,'환산' as 수수료집계구분,계약구분,상품명,월초보험료,환산보험료,0,지점장운영비,'Y' as 마감구분,수금사원코드
--			,'지점운영비' as 수수료구분명,계약일자,조정환산,상품보종,납입방법
--	from	#임시_계약마스터
--	where	지점장운영비 <> 0
--	union all

/*
	select	@마감일자,사원코드,본부코드,지사코드,지점코드,팀코드,'피유치증원수당' as 수수료명,'','',0,'관리자' as 수수료구분,'지급' as 지급구분
			,'정산' as 수수료집계구분,'','',0,0,0,피유치증원수당,'Y' as 마감구분,사원코드
			,'피유치증원수당' as 수수료구분명,'',0,'',''
	from	#임시_사원마스터
	where	피유치증원수당 <> 0
	union all
	select	@마감일자,사원코드,본부코드,지사코드,지점코드,팀코드,'기초활동수당' as 수수료명,'','',0,'관리자' as 수수료구분,'지급' as 지급구분
			,'정산' as 수수료집계구분,'','',0,0,0,기초활동수당,'Y' as 마감구분,사원코드
			,'기초활동수당' as 수수료구분명,'',0,'',''
	from	#임시_사원마스터
	where	기초활동수당 <> 0
	union all
*/



    /*******************************************************************************************
                               결과 반영 (시작)
    *******************************************************************************************/
	-- ⓐ 수수료사원 집계 데이터 insert
	DELETE FROM 수수료상세_사원 WHERE 업적년월 = LEFT(@마감일자,6) AND 본부코드 = @본부코드;

	insert into 수수료상세_사원
		(업적년월,사원코드,본부코드,지사코드,지점코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,상품종류
		,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초,납입방법,적립구분
		,등록자,시스템일자)
	select 지급일자,사원코드,본부코드,지사코드,지점코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명,상품종류
		  ,납입보험료, 환산보험료,0,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초,납입방법,비고
		  ,@등록자,GETDATE()
	from #임시_수수료상세_사원
    /*******************************************************************************************
                               결과 반영 (끝)
    *******************************************************************************************/

    /*******************************************************************************************
                               예외처리 반영 (시작)
    *******************************************************************************************/
	-- ⓑ 예외사항 수수료사원 insert
	-- 20181227 증권번호=일련번호 에서 증권번호 있는 경우 사용, 없는 경우는 일련번호로 로 수정함
	insert into 수수료상세_사원
	      (업적년월 ,사원코드 ,본부코드 ,지사코드 ,지점코드 ,팀코드 ,수수료명 ,제휴사 ,증권번호 ,회차 ,상품명 ,수수료구분 ,지급구분 
		  ,수수료집계구분 ,납입보험료 ,환산보험료 ,지급율 ,지급액 ,기지급일 ,마감구분 ,수금사원코드 
		  ,비고, 등록자, 시스템일자)
	select 업적년월, 수금사원
	      ,isnull(본부코드,''), isnull(지사코드,''), isnull(지점코드,''), isnull(센터코드,'') 
          ,지급_공제항목, isnull(보험사코드,'')
		  ,(CASE WHEN isnull(증권번호,'') <> '' THEN 증권번호 ELSE CONVERT(VARCHAR(20),일련번호) END) AS 증권번호
		  , 0 AS 회차, '' AS 상품명
          ,(case when 시책여부='Y' then '시책' else '예외처리' end)  AS 수수료구분
          ,(case when (과표여부='Y' and 기지급공제여부 = 'N') then '과표' else '비과표' end) AS 지급구분
          ,'지급율' AS 수수료집계구분
		  ,0 AS 납입보험료, 0 AS 환산보험료, 0 AS 지급율
          ,isnull(지급액,0)-isnull(공제액,0), '' AS 기지급일, 'Y' AS 마감구분, '' AS 수금사원코드
		  ,(지급_공제항목+' / '+비고) AS 비고
		  ,@등록자
		  ,GETDATE() 
     from	Pay_수수료_예외처리2V a
     where	업적년월 = LEFT(@마감일자,6) 
	 and	본부코드 = @본부코드
	 and	예외처리구분 = '지급'
    /*******************************************************************************************
                               예외처리 반영 (끝)
    *******************************************************************************************/

	DROP TABLE #임시_사원마스터
	DROP TABLE #임시_계약마스터;
	DROP TABLE #임시_수수료상세_사원;
END
