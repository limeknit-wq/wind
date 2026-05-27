
-- 신전산 MegaNet 반영 완료 
-- =============================================
-- Author:김종진
-- Create date: 2015.07.14
-- Description:	지급수수료(환산) 계약별 데이터 조회

-- exec P_지급수수료_계약별조회 '20161031', '0000012' ,''

-- =============================================
CREATE PROCEDURE [dbo].[P_지급수수료_계약별조회]
(
	@업적년월	varchar(8) = ''
	,@본부코드	varchar(10)	= ''
	,@사원코드	varchar(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n사원코드 varchar(15)
		,@n업적년월 varchar(10)
	
	select @n업적년월 = convert(varchar(8), dateadd(dd, -1, dateadd(mm, 1, left(@업적년월, 6) + '01')), 112);
	select @n사원코드 = case when @사원코드 = '' then '%' else @사원코드+'%' end;

	create table #tmp수수료(
		 제휴사		varchar(10)
		,증권번호	varchar(50)
		,계약일자	varchar(10)
		,상품명		varchar(100)
		,납입회차	int	default 0
		,분배율		float	default 0
		,사원코드	varchar(15)
		,구분		varchar(10)
		,초회수수료	numeric(18,2) default 0
		,유지수수료	numeric(18,2) default 0
		,부활수수료	numeric(18,2) default 0
		,환수수수료	numeric(18,2) default 0

		,팀장수수료		numeric(18,2) default 0
		,지점장수수료	numeric(18,2) default 0

		,팀장운영비		numeric(18,2) default 0
		,지점장운영비	numeric(18,2) default 0

		,리크루팅수당	numeric(18,2) default 0
		,장기근속수당	numeric(18,2) default 0

		,납입보험료	int	default 0
		,환산보험료	int	default 0
		,조정환산	float default 0
		,상품보종	varchar(10)
	)

	-- 수수료결과 --------------------------------------------------------------------
	insert into #tmp수수료(
		   제휴사,증권번호,초회수수료,유지수수료,부활수수료,환수수수료
		   ,팀장수수료,팀장운영비,지점장수수료,지점장운영비,리크루팅수당,장기근속수당
	)
	select	제휴사,증권번호
			,sum(case when 수수료명 in('초회수수료','일반수수료','자동차수수료') then 지급액 else 0 end) as 초회수수료
			,sum(case when 수수료명 in('유지수수료','갱신수수료') then 지급액 else 0 end) as 유지수수료
			,sum(case when 수수료명 = '부활수수료' then 지급액 else 0 end) as 부활수수료
			,sum(case when 수수료명 = '환수수수료' then 지급액 else 0 end) as 환수수수료

			,sum(case when 수수료명 = '팀장수수료' then 지급액 else 0 end) as 팀장수수료
			,sum(case when 수수료명 = '팀장운영비' then 지급액 else 0 end) as 팀장운영비

			,sum(case when 수수료명 = '지점장수수료' then 지급액 else 0 end) as 지점장수수료
			,sum(case when 수수료명 = '지점장운영비' then 지급액 else 0 end) as 지점장운영비

			,sum(case when 수수료명 = '리크루팅수당' then 지급액 else 0 end) as 리크루팅수당
			,sum(case when 수수료명 = '장기근속수당' then 지급액 else 0 end) as 장기근속수당
	from	 수수료상세_사원
	where	 업적년월 = @n업적년월
	and		 사원코드 like @n사원코드
	and		 본부코드 = @본부코드
	and		 수수료명 in('초회수수료','일반수수료','자동차수수료','유지수수료','갱신수수료','부활수수료','환수수수료'
						,'팀장수수료','팀장운영비','지점장수수료','지점장운영비','리크루팅수당','장기근속수당')
	group by 제휴사,증권번호

	update	a
	set		a.사원코드 = (select max(수금사원코드) from 수수료상세_사원 as b where b.제휴사 = a.제휴사 and b.증권번호 = a.증권번호 and b.업적년월 = @n업적년월)
			,납입보험료 = (select max(납입보험료) from 수수료상세_사원 as b where b.제휴사 = a.제휴사 and b.증권번호 = a.증권번호 and b.업적년월 = @n업적년월)
			,환산보험료 = (select max(환산보험료) from 수수료상세_사원 as b where b.제휴사 = a.제휴사 and b.증권번호 = a.증권번호 and b.업적년월 = @n업적년월)
			,조정환산	= (select max(정산월초) from 수수료상세_사원 as b where b.제휴사 = a.제휴사 and b.증권번호 = a.증권번호 and b.업적년월 = @n업적년월)
			,계약일자	= (select max(계약일자) from 수수료상세_사원 as b where b.제휴사 = a.제휴사 and b.증권번호 = a.증권번호 and b.업적년월 = @n업적년월)
			,상품보종	= (select max(상품보종) from 수수료상세_사원 as b where b.제휴사 = a.제휴사 and b.증권번호 = a.증권번호 and b.업적년월 = @n업적년월)
	from	#tmp수수료 as a

-- select * from 수수료상세_사원 where 업적년월 = '20161031' and 증권번호 ='0000770330011'
-- select * from 수수료계약업로드 where 적용월 = left(@n업적년월,6) and 지급구분 = @본부코드
-- select * from #tmp수수료

	-- 결과 ---------------------------------------------------------------------------
	select	
			 x.사원코드 as 사원코드 ,z.사원명 ,z.직책 AS 직책명
			,x.계약일자	,x.제휴사 AS 보험사
			,Y.NM_CODE as 보험사명
			,x.증권번호 ,x.납입회차 as 회차 ,x.상품보종
			,x.납입보험료 ,x.환산보험료 ,x.조정환산

			,case when exists(select 'X' from 수수료공유자 where 제휴사 = x.제휴사 and 증권번호 = replace(x.증권번호,'-',''))
			      then '분배'
			      else ''
			 end as 분배구분

	        ,floor(x.초회수수료) as 초회수수료 
			,floor(x.유지수수료) as 유지수수료 
			,floor(x.부활수수료) as 부활수수료 
			,floor(x.환수수수료) as 환수수수료

			,floor(x.팀장수수료) as 팀장수수료
			,floor(x.팀장운영비) as 팀장운영비

			,floor(x.지점장수수료) as 지점장수수료
			,floor(x.지점장운영비) as 지점장운영비

			,floor(x.리크루팅수당) as 리크루팅수당
			,floor(x.장기근속수당) as 장기근속수당


	        ,floor((x.초회수수료+x.유지수수료+x.부활수수료+팀장수수료+x.지점장수수료+리크루팅수당+장기근속수당+팀장운영비+지점장운영비) 
					- ABS(x.환수수수료)
			 ) as 수수료합계

			,Z.사업단명,z.본부명,z.지점명,Z.센터명,z.팀명
			,case when z.팀명 <> ''	then z.사업단명+'〉'+z.본부명+'〉'+z.지점명+'〉'+z.센터명+'〉'+z.팀명
				  when z.센터명 <> '' then z.사업단명+'〉'+z.본부명+'〉'+z.지점명+'〉'+z.센터명
				  when z.지점명 <> '' then z.사업단명+'〉'+z.본부명+'〉'+z.지점명
				  when z.본부명 <> '' then z.사업단명+'〉'+z.본부명
				  else z.사업단명
			 end as 영업조직

			 ,x.구분
	from	#tmp수수료 as x
	inner join 
			사원마스터V as z (nolock) 
	on		x.사원코드 = z.사원코드
	left outer join
			SY_HRCODE as y (nolock)
	on		x.제휴사 = y.CD_CODE
	and		y.CL_CODE = 'IS01'


END
