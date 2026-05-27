
-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author: 김종진
-- Create date: 2015.12.03
-- Description:	메가-솔로몬 사원별 수수료집계

-- exec P_수수료상세_사원_솔로몬 '20200131', '0000000000767', 'M050001'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료상세_사원_솔로몬_확인중](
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
	      ,@업적년월       VARCHAR(6) = ''
	      ,@업적년월말일자 VARCHAR(8) = ''

	set @시작일자 = '20150301';
	set @현재일자 = convert(varchar(8),getdate(),112);

	SET @업적년월     = LEFT(@마감일자,6);
	SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MM,1,@업적년월+'01')),112);

	--마감일자 (6자리: 마감년월) 화면에서 전달함으로... 마감년월 말일자로 설정
	SET @마감일자 = @업적년월말일자;

   --*************************** 임시테이블 생성 (시작) ***************************
	create table #임시_사원마스터(
		 사원코드		varchar(10)
	    ,직급코드		varchar(10)
	    ,직급명			varchar(20)
        ,재직구분		varchar(10) 
        ,본부코드		varchar(10)
        ,지사코드		varchar(10) 
        ,지점코드		varchar(10) 
        ,센터코드		varchar(10)
        ,팀코드			varchar(10)
        ,유치사원코드	varchar(15)
		,입사일자		varchar(10)
		,장기지급		varchar(5)
		,일반지급		varchar(5)
		,자동차지급		varchar(5)
	)

	create table #임시_계약마스터(
		 증권번호		varchar(50)
		,계약일자		varchar(10)
		,보험사코드		varchar(10)
		,모집사원코드	varchar(15)
		,수금사원코드	varchar(15)
		,팀장코드		varchar(15)
		,지점장코드		varchar(15)
		,본부장코드		varchar(15)
		,보험사구분		varchar(10)
		,계약상태		varchar(10)
		,상품구분		varchar(20)
		,상품보종		varchar(20)
		,납입방법		varchar(20)
		,상품명			varchar(100)
		,월초보험료		int default 0
		,환산보험료		int default 0
		,납입회차		int default 0
		,경과회차		int default 0
		,본부코드		varchar(10)
		,지사코드		varchar(10)
		,지점코드		varchar(10)
		,센터코드		varchar(10)
		,팀코드			varchar(10)
		,최종납입월도	varchar(10)
		,최종납입일자	varchar(10)
		,수입초회수수료	numeric(18,0) default 0
		,수입유지수수료	numeric(18,0) default 0
		,수입환수수수료	numeric(18,0) default 0
		,수입일반성과	numeric(18,0) default 0
		,수입일반비례	numeric(18,0) default 0
		,수입자동차비례	numeric(18,0) default 0
		,수입자동차성과	numeric(18,0) default 0

		,초회지급율		numeric(5,1) default 0
		,유지지급율		numeric(5,1) default 0
		,일반지급율		numeric(5,1) default 0
		,환수율			numeric(5,1) default 0
		,자동차지급율	numeric(5,1) default 0

		,초회수수료금액	numeric(18,0) default 0
		,유지수수료금액	numeric(18,0) default 0
		,환수수수료금액	numeric(18,0) default 0

		,팀장기본지급율		numeric(5,1) default 0
		,지점장기본지급율	numeric(5,1) default 0
		,본부장기본지급율	numeric(5,1) default 0

		,팀장지급율			numeric(5,1) default 0
		,지점장지급율		numeric(5,1) default 0
		,본부장지급율		numeric(5,1) default 0

		,팀장금액			numeric(18,0) default 0
		,지점장금액			numeric(18,0) default 0
		,본부장금액			numeric(18,0) default 0

		,총지급율			numeric(5,1) default 0
		,SEQNO				numeric(18,0) default 0
	)

	CREATE TABLE #임시_수수료상세_사원(
		 사원코드		varchar(15)
		,본부코드		varchar(10)
		,지사코드		varchar(10)
		,지점코드		varchar(10)
		,센터코드		varchar(10)
		,팀코드			varchar(10)
		,수수료명		varchar(30)
		,제휴사			varchar(50)
		,증권번호		varchar(50)
		,회차			int default 0
		,수수료구분		varchar(20)
		,지급구분		varchar(20)
		,수수료집계구분	varchar(10)
		,상품종류		varchar(50)   --장기/일반/자동차
		,상품명			varchar(200)
		,납입보험료		numeric(18,0) default 0
		,환산보험료		numeric(18,0) default 0
		,지급율			numeric(5,2) 
		,지급액			numeric(18,0) default 0
		,기지급일		varchar(10)
		,마감구분		varchar(20)
		,수금사원코드	varchar(20)
		,수수료구분명	varchar(20)
		,계약일자		varchar(10)
		,상품보종		varchar(20)
		,정산월초		numeric(18,0) default 0
		,비고			varchar(200)
	) 
   --*************************** 임시테이블 생성 (끝) ***************************

-- Step 1. 기초데이터 -------------------------------------------------------------------------------------------------------------------------------
	-- ⓐ 사원정보
	insert into #임시_사원마스터
	      (사원코드,직급코드,직급명,재직구분,본부코드,지사코드,지점코드,센터코드,팀코드,유치사원코드,입사일자,장기지급,일반지급,자동차지급)
	select  a.사원코드,a.직책코드,a.직책,a.재직구분명 AS 재직구분
	        ,a.사업단 AS 본부코드
			,ISNULL(A.본부,'') AS 지사코드
			,ISNULL(A.지점,'') AS 지점코드
			,ISNULL(A.센터,'') AS 센터코드
			,ISNULL(A.팀,'')   AS 팀코드
			,a.유치자코드 ,a.입사일자
			,isnull(b.장기지급,'') as 장기지급 ,isnull(b.일반지급,'') as 일반지급 ,isnull(b.자동차지급,'') as 자동차지급
	FROM	사원마스터V AS A (NOLOCK)
			left outer join
			(select 사원코드,시작일자,종료일자,장기지급,일반지급,자동차지급
			 from	관리자수수료_지급기준 (NOLOCK)
			 where	@마감일자 between 시작일자 and 종료일자) as b 
			on a.사원코드 = b.사원코드
	where	a.사업단 = @본부코드  --'0000000767'

	-- ⓑ 계약정보
	insert into #임시_계약마스터(증권번호,계약일자,보험사코드,수금사원코드,상품구분,상품보종,납입방법,상품명,월초보험료,환산보험료,납입회차,계약상태,최종납입일자
							,수입초회수수료,수입유지수수료,수입환수수수료,수입일반성과,수입일반비례,수입자동차비례,수입자동차성과,SEQNO)
	select	증권번호,계약일자,보험사코드,사원코드,상품종류,보종,납입방법,상품명,보험료,환산보험료,납입회차,'' 납입구분,영수일자
			,초회수수료,유지수수료,환수수수료,일반성과	,0,자동차비례,자동차성과,SEQNO
	from	지급_사업단계약업로드 as a (nolock)
	where	업적년월 = @업적년월
	and		본부코드 = @본부코드
	and		(초회수수료 <> 0 or 유지수수료 <> 0 or 환수수수료 <> 0)
    
    
    /*
	update	a 
	set		계약일자  = (select  min(계약일자)
				        from	지급_사업단계약업로드
						where	증권번호   = a.증권번호
						and		보험사코드 = a.보험사코드
						and		계약일자 <> '')
	from	#임시_계약마스터 as a
	where	계약일자 < left(@마감일자,6)+'01'
*/

	update	a 
	set		경과회차		= (case when datediff(mm, left(계약일자,6)+'01', @마감일자) = 0 then 1 else datediff(mm, left(계약일자,6)+'01', @마감일자) +1 end)
			,최종납입월도	= (case when isnull(최종납입일자,'') = '' then '' else 최종납입일자 end) 
			,보험사구분		= (CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN '생보' ELSE '손보' END) 
			,모집사원코드	= 수금사원코드
	from	#임시_계약마스터 as a

	-- ⓒ 계약-조직정보
	update	a
	set		본부코드	= b.본부코드
			,지사코드	= b.지사코드
			,지점코드	= b.지점코드
			,센터코드	= b.센터코드
			,팀코드		= b.팀코드
	from	#임시_계약마스터 as a
			inner join #임시_사원마스터 as b on a.수금사원코드 = b.사원코드
	
	--팀코드 --> 센터코드 변경됨(※2020.03.26 백성흠 추가)	
	update	a
	set		팀장코드	= isnull(b.사원코드,'')
	from	#임시_계약마스터 as a
			inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드 and a.지사코드 = b.지사코드 
			             and a.지점코드 = b.지점코드 
						 and a.센터코드 = b.센터코드
						 --and a.팀코드 = b.팀코드
	where	b.직급명 = '팀장'

	update	a
	set		지점장코드 = isnull(b.사원코드,'')
	from	#임시_계약마스터 as a
			inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드 and a.지사코드 = b.지사코드 
			                  and a.지점코드 = b.지점코드
	where	b.직급명 = '지점장'

	update	a
	set		본부장코드 = isnull(b.사원코드,'')
	from	#임시_계약마스터 as a
			inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드 and a.지사코드 = b.지사코드
	where	b.직급명 = '본부장'

-- Step 2. 규정정의 ---------------------------------------------------------------------------------------------------------------------------------

	-- 본인계약 지급율
	update	a 
	set		초회지급율 = isnull(dbo.f_지급_규정정의_수입기준(a.계약일자,a.보험사코드,a.보험사구분,a.상품구분
														   ,(case when a.상품구분 = '장기' then '초회지급율'
															      when a.상품구분 = '일반' then '일반지급율'
														          when a.상품구분 = '자동차' then '자동차지급율'
													         end)
                                                            ,a.수금사원코드,a.경과회차),0)
	from	#임시_계약마스터 as a
			inner join #임시_사원마스터 as b on a.수금사원코드 = b.사원코드
	where	(수입초회수수료 <> 0 or 수입유지수수료 <> 0 or 수입환수수수료 <> 0)

	-- OR 지급율
	update	a 
	set		팀장기본지급율 = isnull(dbo.f_지급_규정정의_수입기준(a.계약일자,a.보험사코드,a.보험사구분,a.상품구분
													          ,(case when a.상품구분 = '장기' then '초회지급율'
														             when a.상품구분 = '일반' then '일반지급율'
														             when a.상품구분 = '자동차' then '자동차지급율'
													            end)
													          ,a.팀장코드,a.경과회차),0)
	from	#임시_계약마스터 as a
	where	isnull(a.팀장코드,'') <> ''

	update	a 
	set		지점장기본지급율 = isnull(dbo.f_지급_규정정의_수입기준(a.계약일자,a.보험사코드,a.보험사구분,a.상품구분
													            ,(case when a.상품구분 = '장기' then '초회지급율'
														               when a.상품구분 = '일반' then '일반지급율'
														               when a.상품구분 = '자동차' then '자동차지급율'
													              end)
													            ,a.지점장코드,a.경과회차),0)
	from	#임시_계약마스터 as a
	where	isnull(지점장코드,'') <> ''

	update	a 
	set		본부장기본지급율 = isnull(dbo.f_지급_규정정의_수입기준(a.계약일자,a.보험사코드,a.보험사구분,a.상품구분
													            ,(case when a.상품구분 = '장기' then '초회지급율'
														               when a.상품구분 = '일반' then '일반지급율'
														               when a.상품구분 = '자동차' then '자동차지급율'
													               end)
													            ,a.본부장코드,a.경과회차),0)
	from	#임시_계약마스터 as a
	where	isnull(본부장코드,'') <> ''

	-- 장기 환수율
	update	a 
	set		환수율 = dbo.f_지급_환수규정_수입기준(계약일자,본부코드,지사코드,지점코드,보험사코드,상품보종,경과회차)
	from	#임시_계약마스터 as a
	where	수입환수수수료 <> 0
	and		상품구분 = '장기'

	update	a
	set		팀장기본지급율 = case when 상품구분 = '장기' then (case when b.장기지급 = 'Y' then 팀장기본지급율 else 0 end)
	                             when 상품구분 = '일반' then (case when b.일반지급 = 'Y' then 팀장기본지급율 else 0 end)
							     when 상품구분 = '자동차' then (case when b.자동차지급 = 'Y' then 팀장기본지급율 else 0 end)
						    end
	from	#임시_계약마스터 as a
			inner join #임시_사원마스터 as b on a.팀장코드 = b.사원코드 
	where	isnull(팀장코드,'') <> ''



	-- 오버라이드 지급율 계산
	update	a
	set		팀장지급율 = case when 초회지급율 <> 0 then (case when 팀장기본지급율 <> 0 then 팀장기본지급율 - 초회지급율 else 0 end)
							 else 0
						 end
	from	#임시_계약마스터 as a
	where	isnull(팀장코드,'') <> ''

	update	a
	set		지점장지급율 = case when 지점장기본지급율 <> 0 
							   then (case when 팀장기본지급율 <> 0 then 지점장기본지급율 - 팀장기본지급율 else 지점장기본지급율 - 초회지급율 end)
							   else 0
						  end
	from	#임시_계약마스터 as a
	where	isnull(지점장코드,'') <> ''

	update	a
	set		본부장지급율 = case when (본부장기본지급율 <> 0 and 초회지급율 < 100)
							   then (case when 지점장기본지급율 <> 0 then 본부장기본지급율 - 지점장기본지급율 
							              when 팀장기본지급율 <> 0 then 본부장기본지급율 - 팀장기본지급율 
							              else 본부장기본지급율 - 초회지급율 
						             end)
							   else 0
						  end
	from	#임시_계약마스터 as a
	where	isnull(본부장코드,'') <> ''


-- Step 3. 수수료 계산 -------------------------------------------------------------------------------------------------------------------------------
	-- 초회&유지수수료
	update	x 
	set		x.초회수수료금액 = 수입초회수수료 * 초회지급율/ 100.0
	from	#임시_계약마스터 as x
	where	수입초회수수료 <> 0 

	update	x 
	set		x.유지수수료금액 = 수입유지수수료 * 초회지급율 / 100.0
	from	#임시_계약마스터 as x
	where	수입유지수수료 <> 0 

	-- 환수수수료 
/*
	update	x 
	set		x.환수수수료금액 = 수입환수수수료 * 환수율 / 100.0
	from	#임시_계약마스터 as x
	where	x.수입환수수수료	<> 0
	and		x.상품구분 = '장기'
*/

	update	x 
	set		x.환수수수료금액 = 수입환수수수료 * 초회지급율 / 100.0
	from	#임시_계약마스터 as x
	where	x.수입환수수수료	<> 0
	and		x.상품구분 in('일반','자동차')

	-- ⓒ OVR수수료
	update	x 
	set		x.팀장금액 = case when 초회수수료금액 <> 0 then 수입초회수수료 * 팀장지급율 / 100.0
							 when 유지수수료금액 <> 0 then 수입유지수수료 * 팀장지급율 / 100.0
							 when 환수수수료금액 <> 0 then 수입환수수수료 * 팀장지급율 / 100.0
							 else 0
						 end
	from	#임시_계약마스터 as x
	where	(x.팀장코드 <> '' and x.팀장지급율 <> 0)

	update	x 
	set		x.지점장금액 = case when 초회수수료금액 <> 0 then 수입초회수수료 * 지점장지급율 / 100.0
							   when 유지수수료금액 <> 0 then 수입유지수수료 * 지점장지급율 / 100.0
							   when 환수수수료금액 <> 0 then 수입환수수수료 * 지점장지급율 / 100.0
							   else 0
						 end
	from	#임시_계약마스터 as x
	where	(x.지점장코드 <> '' and x.지점장지급율 <> 0)

	update	x 
	set		x.본부장금액 = case when 초회수수료금액 <> 0 then 수입초회수수료 * 본부장지급율 / 100.0
							   when 유지수수료금액 <> 0 then 수입유지수수료 * 본부장지급율 / 100.0
							   when 환수수수료금액 <> 0 then 수입환수수수료 * 본부장지급율 / 100.0
							   else 0
						 end
	from	#임시_계약마스터 as x
	where	(x.본부장코드 <> '' and x.본부장지급율 <> 0)

-- Step 4. 계약별 FC 결과 ==================================================================================================
   insert into #임시_수수료상세_사원
          (사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
		  ,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분
	      ,상품종류,상품명,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초)
	select	수금사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
	        ,'초회수수료' as 수수료명,보험사코드,증권번호,납입회차,'FC' as 수수료구분, '지급' as 지급구분
			,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호 ORDER BY 보험사코드, 증권번호)) as 수수료집계구분
			,상품구분
			,상품명,월초보험료,환산보험료
			,(case when 상품구분 = '장기' then 초회지급율 
			       when 상품구분 = '일반' then 일반지급율 
			       when 상품구분 = '자동차' then 자동차지급율 
			       else 0 
			  end)
			,초회수수료금액,'Y' as 마감구분,수금사원코드,'초회지급수수료' as 수수료구분명,계약일자,상품구분,SEQNO
	from	#임시_계약마스터
	where	초회수수료금액 <> 0
	union all
	select	수금사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
	        ,'유지수수료' as 수수료명,보험사코드,증권번호,납입회차,'FC' as 수수료구분,'지급' as 지급구분
			,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호 ORDER BY 보험사코드, 증권번호)) as 수수료집계구분
			,상품구분
			,상품명,월초보험료,환산보험료
			,(case when 상품구분 = '장기' then 초회지급율 
			       when 상품구분 = '일반' then 일반지급율 
			       when 상품구분 = '자동차' then 자동차지급율 
			       else 0 
			  end)
			,유지수수료금액,'Y' as 마감구분,수금사원코드,'유지지급수수료' as 수수료구분명,계약일자,상품구분,SEQNO
	from	#임시_계약마스터
	where	유지수수료금액 <> 0

	union all
	select	수금사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
	        ,'환수수수료' as 수수료명,보험사코드,증권번호,납입회차,'FC' as 수수료구분,'환수' as 지급구분
			,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호 ORDER BY 보험사코드, 증권번호)) as 수수료집계구분
			,상품구분
			,상품명,월초보험료,환산보험료
			,(case when 상품구분 = '장기' then 초회지급율 
			          when 상품구분 = '일반' then 일반지급율 
			          when 상품구분 = '자동차' then 자동차지급율 
			          else 0 
			  end)
			,환수수수료금액,'Y' as 마감구분,수금사원코드,'환수수수료' as 수수료구분명,계약일자,상품구분,SEQNO
	from	#임시_계약마스터
	where	환수수수료금액 <> 0

	union all
	select	팀장코드,본부코드,지사코드,지점코드,센터코드,팀코드
	        ,'팀장수수료' as 수수료명,보험사코드,증권번호,납입회차,'FC' as 수수료구분,'지급' as 지급구분
			,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호 ORDER BY 보험사코드, 증권번호)) as 수수료집계구분
			,상품구분
			,상품명,월초보험료,환산보험료,팀장기본지급율,팀장금액,'Y' as 마감구분,수금사원코드,'팀장수수료' as 수수료구분명,계약일자,상품구분,SEQNO
	from	#임시_계약마스터
	where	팀장금액 <> 0
	union all
	select	지점장코드,본부코드,지사코드,지점코드,센터코드,팀코드
	        ,'지점장수수료' as 수수료명,보험사코드,증권번호,납입회차,'관리자' as 수수료구분,'지급' as 지급구분
			,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호 ORDER BY 보험사코드, 증권번호)) as 수수료집계구분
			,상품구분
			,상품명,월초보험료,환산보험료,지점장기본지급율,지점장금액,'Y' as 마감구분,수금사원코드,'지점장수수료' as 수수료구분명,계약일자,상품구분,SEQNO
	from	#임시_계약마스터
	where	지점장금액 <> 0
	union all
	select	본부장코드,본부코드,지사코드,지점코드,센터코드,팀코드
           	,'본부장수수료' as 수수료명,보험사코드,증권번호,납입회차,'관리자' as 수수료구분,'지급' as 지급구분
			,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호 ORDER BY 보험사코드, 증권번호)) as 수수료집계구분
			,상품구분
			,상품명,월초보험료,환산보험료,본부장기본지급율,본부장금액,'Y' as 마감구분,수금사원코드,'본부장수수료' as 수수료구분명,계약일자,상품구분,SEQNO
	from	#임시_계약마스터
	where	본부장금액 <> 0





    select * from #임시_수수료상세_사원 where 사원코드 = 'M050277'


    -- exec P_수수료상세_사원_솔로몬_확인중 '20220430', '0000000767', 'M050001'
    return


	
	-- ⓐ 지급율 update
	update	a
	set		FC지급율      = b.초회지급율
			,팀장지급율   = case when 팀장금액 <> 0 then b.팀장기본지급율 else 0 end
			,지점장지급율 = case when 지점장금액 <> 0 then b.지점장기본지급율 else 0 end
			,본부장지급율 = case when 본부장금액 <> 0 then b.본부장기본지급율 else 0 end
			,환수율       = (case when b.상품구분 = '장기' then b.환수율 else b.초회지급율 end) 
	from	지급_사업단계약업로드 as a (nolock)
			join #임시_계약마스터 as b on a.계약일자 = b.계약일자 and a.사원코드 = b.수금사원코드 and a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
	where	a.업적년월 = @업적년월
	and		a.본부코드 = @본부코드

    /*******************************************************************************************
                               결과 반영 (시작)
    *******************************************************************************************/
	-- ⓑ 수수료사원 집계 데이터 insert
	DELETE FROM 수수료상세_사원 WHERE 업적년월 = @업적년월 AND 본부코드 = @본부코드;

	insert into 수수료상세_사원
	      (업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
		  ,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명
		  ,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초
		  ,상품종류
	      ,등록자,시스템일자)
	select	@업적년월
	       ,사원코드
		   ,@본부코드 --※조직변경한 사람이 존재함으로 본부코드 고정
		   ,지사코드,지점코드,센터코드,팀코드
		   ,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명
		   ,납입보험료, 환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초
		   ,상품종류  ---장기/일반/자동차
		   ,@등록자,GETDATE()
	from	#임시_수수료상세_사원
    /*******************************************************************************************
                               결과 반영 (끝)
    *******************************************************************************************/

    /*******************************************************************************************
                               예외처리 반영 (시작)
    *******************************************************************************************/
	-- ⓒ 예외사항 수수료사원 insert
	insert into 수수료상세_사원
	      (업적년월 ,사원코드 ,본부코드 ,지사코드 ,지점코드 ,센터코드, 팀코드 
		  ,수수료명 ,제휴사 ,증권번호 ,회차 ,상품명 ,수수료구분 ,지급구분 
		  ,수수료집계구분 ,납입보험료 ,환산보험료 ,지급율 ,지급액 ,기지급일 ,마감구분 ,수금사원코드
		  ,비고, 등록자, 시스템일자)
	select 업적년월, 수금사원
	      ,isnull(본부코드,''), isnull(지사코드,''), isnull(지점코드,''), isnull(센터코드,'') , isnull(팀코드,'') 
          ,지급_공제항목, isnull(보험사코드,'')
		  ,일련번호 AS 증권번호, 0 AS 회차, '' AS 상품명
          ,(case when 시책여부='Y' then '시책' else '예외처리' end) AS 수수료구분
          ,(case when (과표여부='Y' and 원천세공제여부 ='N')then '과표' else '비과표' end) AS 지급구분
          ,'지급율' AS 수수료집계구분
		  ,0 AS 납입보험료, 0 AS 환산보험료, 0 AS 지급율
          ,isnull(지급액,0)-isnull(공제액,0), '' AS 기지급일, 'Y' AS 마감구분, '' AS 수금사원코드
		  ,(지급_공제항목+' / '+비고) AS 비고
		  ,@등록자
		  ,GETDATE() 
     from	Pay_수수료_예외처리2V a
     where	업적년월 = @업적년월
	 and	본부코드 = @본부코드
	 and	예외처리구분 = '지급'
    /*******************************************************************************************
                               예외처리 반영 (끝)
    *******************************************************************************************/

	DROP TABLE #임시_사원마스터
	DROP TABLE #임시_계약마스터;
	DROP TABLE #임시_수수료상세_사원;

END
