
-- =============================================
-- Author:	김종진
-- Create date: 2015.07.21
-- Description:	지급수수료 제휴사-증권번호별 상세조회

-- exec P_지급수수료_환산계약별 '0000016', '20160531','증번'
-- select 비밀번호,* from 사원마스터V where 사원명 like '%배정환%' -- M820001 /  mega4510
-- 2021.04.29 메가리치 테이블 분리
-- =============================================
CREATE PROCEDURE [dbo].[P_지급수수료_환산계약별]
(
	 @본부코드	varchar(10) = ''
	,@마감일자	varchar(8)  = ''
	,@구분		varchar(10) = ''
	
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = '상세'
	begin

		if @본부코드 ='0000000003'
		begin
			select	a.사원코드 as 지급사원코드
					,b.사원명 as 지급사원명
					,b.직책 AS 직책명
					,c.NM_CODE AS 보험사명 
					,a.증권번호,a.상품명,a.납입보험료,a.환산보험료
					,a.계약일자
					,a.수수료명
					,a.지급액
					,b.사업단명 as 사업단,b.본부명,b.지점명,b.센터명
			from	수수료상세_사원_메가리치 as a (NOLOCK)
			inner join
					사원마스터V as b (NOLOCK)
			on		a.사원코드 = b.사원코드
			inner join 
					SY_HRCODE as c (NOLOCK)
			on		a.제휴사 = c.CD_CODE
			AND		C.CL_CODE = 'IS01'
			where	a.업적년월 = @마감일자
			and		a.본부코드 = @본부코드
			and		a.지급구분 in('지급','환수')
			order by 제휴사,증권번호,a.사원코드
		end
		else 
		begin
			select	a.사원코드 as 지급사원코드
					,b.사원명 as 지급사원명
					,b.직책 AS 직책명
					,c.NM_CODE AS 보험사명 
					,a.증권번호,a.상품명,a.납입보험료,a.환산보험료
					,a.계약일자
					,a.수수료명
					,a.지급액
					,b.사업단명 as 사업단,b.본부명,b.지점명,b.센터명
			from	수수료상세_사원 as a (NOLOCK)
			inner join
					사원마스터V as b (NOLOCK)
			on		a.사원코드 = b.사원코드
			inner join 
					SY_HRCODE as c (NOLOCK)
			on		a.제휴사 = c.CD_CODE
			AND		C.CL_CODE = 'IS01'
			where	a.업적년월 = @마감일자
			and		a.본부코드 = @본부코드
			and		a.지급구분 in('지급','환수')
			order by 제휴사,증권번호,a.사원코드
		end
	end --end of if:상세

	if @구분 = '증번'
	begin

		create table #tmp수수료(
			 사원코드	varchar(15)
			,제휴사		varchar(10)
			,증권번호	varchar(50)
			,초회수수료	numeric(18,0) default 0
			,선지급수수료 numeric(18,0) default 0
			,유지수수료	numeric(18,0) default 0
			,환수수수료	numeric(18,0) default 0
			,부활수수료	numeric(18,0) default 0
			,본부장수수료		numeric(18,0) default 0
			,지점장수수료		numeric(18,0) default 0
			,팀장수수료			numeric(18,0) default 0
			,본부장환수수수료	numeric(18,0) default 0
			,지점장환수수수료	numeric(18,0) default 0
			,팀장환수수수료		numeric(18,0) default 0
			,본부장부활수수료	numeric(18,0) default 0
			,지점장부활수수료	numeric(18,0) default 0
			,팀장부활수수료		numeric(18,0) default 0
			,증원수수료			numeric(18,0) default 0
			,상품명		varchar(100)
			,상품보종	varchar(20)
			,계약일자	varchar(10)
			,계약자		varchar(50)
			,납입방법	varchar(20)
			,납입회차	int
			,최종납입월도	varchar(10)
			,최종납입일자	varchar(10)
			,계약상태		varchar(20)
			,계약상세상태	varchar(20)
			,납입보험료		numeric(18,0) default 0
			,환산보험료		numeric(18,0) default 0
			,정산환산		numeric(18,0) default 0
		);

		if @본부코드 ='0000000003'
		begin
			insert into #tmp수수료(사원코드,제휴사,증권번호,초회수수료,선지급수수료,유지수수료,환수수수료,부활수수료,증원수수료
								  ,본부장수수료,지점장수수료,팀장수수료,본부장환수수수료,지점장환수수수료,팀장환수수수료
								  ,본부장부활수수료,지점장부활수수료,팀장부활수수료)
			select	사원코드,제휴사,증권번호
					,sum(case when 수수료명 IN ('초회수수료','모집수수료') then 지급액 else 0 end) as 초회수수료
					,sum(case when 수수료명 = '선지급수수료' then 지급액 else 0 end) as 선지급수수료
					,sum(case when 수수료명 IN ('유지수수료','계약관리수수료') then 지급액 else 0 end) as 유지수수료
					,sum(case when 수수료명 = '환수수수료' then 지급액 else 0 end) as 환수수수료
					,sum(case when 수수료명 = '부활수수료' then 지급액 else 0 end) as 부활수수료
					,sum(case when 수수료명 = '증원수수료' then 지급액 else 0 end) as 증원수수료

					,sum(case when 수수료명 = '본부장수수료' then 지급액 else 0 end) as 본부장수수료
					,sum(case when 수수료명 in('지점장수수료','지점장A수수료') then 지급액 else 0 end) as 지점장수수료
					,sum(case when 수수료명 in('팀장수수료','팀장A수수료') then 지급액 else 0 end) as 팀장수수료
					,sum(case when 수수료명 = '본부장환수수수료' then 지급액 else 0 end) as 본부장환수수수료
					,sum(case when 수수료명 = '지점장환수수수료' then 지급액 else 0 end) as 지점장환수수수료
					,sum(case when 수수료명 = '팀장환수수수료' then 지급액 else 0 end) as 팀장환수수수료
					,sum(case when 수수료명 = '본부장부활수수료' then 지급액 else 0 end) as 본부장부활수수료
					,sum(case when 수수료명 = '지점장부활수수료' then 지급액 else 0 end) as 지점장부활수수료
					,sum(case when 수수료명 = '팀장부활수수료' then 지급액 else 0 end) as 팀장부활수수료
			from	수수료상세_사원_메가리치 (NOLOCK)
			where	업적년월 = @마감일자
			and		본부코드 = @본부코드
			and		지급구분 in('지급','환수')
			group by 사원코드,제휴사,증권번호;

			-- 항목별 데이터 업데이트
			update	a
			set		상품명		= b.상품명 
					,상품보종	= b.상품보종
					,계약일자	= b.계약일자
					,계약자		= b.계약자
					,납입방법	= b.납입방법
					,납입회차	= b.회차
					,납입보험료	= b.납입보험료
					,환산보험료	= b.환산보험료
					,정산환산	= b.정산월초
			from	#tmp수수료 as a
			inner join 
					(select 제휴사,증권번호
							,min(상품종류) 상품종류,min(납입방법) 납입방법,min(상품명) 상품명,min(납입보험료) 납입보험료,min(회차) 회차
							,min(환산보험료) 환산보험료,min(수금사원코드) 수금사원코드,min(계약자) 계약자,min(계약일자) 계약일자,min(상품보종) 상품보종,min(정산월초) 정산월초
					 from	 수수료상세_사원_메가리치 (NOLOCK)
					 where	 업적년월 = @마감일자
					 and	 본부코드 = @본부코드
					 and	 수수료명 in('초회수수료','모집수수료','계약관리수수료','선지급수수료','유지수수료','환수수수료','부활수수료')
					 group by 제휴사,증권번호) as b
			 on		a.제휴사 = b.제휴사
			 and	a.증권번호 = b.증권번호
		end
		else
		begin
		
			insert into #tmp수수료(사원코드,제휴사,증권번호,초회수수료,선지급수수료,유지수수료,환수수수료,부활수수료,증원수수료
								  ,본부장수수료,지점장수수료,팀장수수료,본부장환수수수료,지점장환수수수료,팀장환수수수료
								  ,본부장부활수수료,지점장부활수수료,팀장부활수수료)
			select	사원코드,제휴사,증권번호
					,sum(case when 수수료명 IN ('초회수수료','모집수수료') then 지급액 else 0 end) as 초회수수료
					,sum(case when 수수료명 = '선지급수수료' then 지급액 else 0 end) as 선지급수수료
					,sum(case when 수수료명 IN ('유지수수료','계약관리수수료')  then 지급액 else 0 end) as 유지수수료
					,sum(case when 수수료명 = '환수수수료' then 지급액 else 0 end) as 환수수수료
					,sum(case when 수수료명 = '부활수수료' then 지급액 else 0 end) as 부활수수료
					,sum(case when 수수료명 = '증원수수료' then 지급액 else 0 end) as 증원수수료

					,sum(case when 수수료명 = '본부장수수료' then 지급액 else 0 end) as 본부장수수료
					,sum(case when 수수료명 in('지점장수수료','지점장A수수료') then 지급액 else 0 end) as 지점장수수료
					,sum(case when 수수료명 in('팀장수수료','팀장A수수료') then 지급액 else 0 end) as 팀장수수료
					,sum(case when 수수료명 = '본부장환수수수료' then 지급액 else 0 end) as 본부장환수수수료
					,sum(case when 수수료명 = '지점장환수수수료' then 지급액 else 0 end) as 지점장환수수수료
					,sum(case when 수수료명 = '팀장환수수수료' then 지급액 else 0 end) as 팀장환수수수료
					,sum(case when 수수료명 = '본부장부활수수료' then 지급액 else 0 end) as 본부장부활수수료
					,sum(case when 수수료명 = '지점장부활수수료' then 지급액 else 0 end) as 지점장부활수수료
					,sum(case when 수수료명 = '팀장부활수수료' then 지급액 else 0 end) as 팀장부활수수료
			from	수수료상세_사원 (NOLOCK)
			where	업적년월 = @마감일자
			and		본부코드 = @본부코드
			and		지급구분 in('지급','환수')
			group by 사원코드,제휴사,증권번호;

			-- 항목별 데이터 업데이트
			update	a
			set		상품명		= b.상품명 
					,상품보종	= b.상품보종
					,계약일자	= b.계약일자
					,계약자		= b.계약자
					,납입방법	= b.납입방법
					,납입회차	= b.회차
					,납입보험료	= b.납입보험료
					,환산보험료	= b.환산보험료
					,정산환산	= b.정산월초
			from	#tmp수수료 as a
			inner join 
					(select 제휴사,증권번호
							,min(상품종류) 상품종류,min(납입방법) 납입방법,min(상품명) 상품명,min(납입보험료) 납입보험료,min(회차) 회차
							,min(환산보험료) 환산보험료,min(수금사원코드) 수금사원코드,min(계약자) 계약자,min(계약일자) 계약일자,min(상품보종) 상품보종,min(정산월초) 정산월초
					 from	 수수료상세_사원 (NOLOCK)
					 where	 업적년월 = @마감일자
					 and	 본부코드 = @본부코드
					 and	 수수료명 in('초회수수료','모집수수료','계약관리수수료','선지급수수료','유지수수료','환수수수료','부활수수료')
					 group by 제휴사,증권번호) as b
			 on		a.제휴사 = b.제휴사
			 and	a.증권번호 = b.증권번호
		end
		-- 입력기반 수수료계산(계약마스터_GA_2V): 미래라이프 0000000008 / 아이팜스 0000000012 / 파워인슈넷 0000000016 
		-- 업로드기반(수입) 수수료계산(계약마스터2V) : 메가라펫 0000000002 / 메가솔로몬 0000000767 
		if @본부코드 in('0000000008','0000000012','0000000016')
		begin
			update	a
			set		상품명		= (case when isnull(a.상품명,'') = '' then b.상품명 else a.상품명 end)
					,상품보종	= (case when isnull(a.상품보종,'') = '' then b.상품종류 else a.상품보종 end)
					,계약일자	= (case when isnull(a.계약일자,'') = '' then b.계약일자 else a.계약일자 end)
					,계약자		= (case when isnull(a.계약자,'') = '' then b.계약자 else a.계약자 end)
					,납입방법	= (case when isnull(a.납입방법,'') = '' then b.납입방법 else a.납입방법 end)
					--,납입회차	= (case when isnull(a.납입회차,0) = 0 then b.납입회차 else a.납입회차 end)
					,납입보험료	= (case when isnull(a.납입보험료,0) = 0 then b.납입보험료 else a.납입보험료 end)
					,환산보험료	= (case when isnull(a.환산보험료,0) = 0 then b.환산보험료 else a.환산보험료 end)
					,최종납입월도	= (case when isnull(a.최종납입월도,'') = '' then b.최종납입월도 else a.최종납입월도 end)
					,최종납입일자	= (case when isnull(a.최종납입일자,'') = '' then b.최종납입일자 else a.최종납입일자 end)
					,계약상태		= (case when isnull(a.계약상태,'') = '' then b.계약상태명 else a.계약상태 end)
					,계약상세상태	= (case when isnull(a.계약상세상태,'') = '' then b.계약상세상태 else a.계약상세상태 end)
			from	#tmp수수료 as a
			inner join 
					계약마스터_GA_2V as b (nolock) 
			on		a.제휴사 = b.제휴사 
			and		a.증권번호 = b.증권번호
		end
		else
		begin
			update	a
			set		상품명		= (case when isnull(a.상품명,'') = ''	then b.상품명 else a.상품명 end)
					,상품보종	= (case when isnull(a.상품보종,'') = '' then b.상품종류 else a.상품보종 end)
					,계약일자	= (case when isnull(a.계약일자,'') = '' then b.계약일자 else a.계약일자 end)
					,계약자		= (case when isnull(a.계약자,'') = ''	then b.계약자명 else a.계약자 end)
					,납입방법	= (case when isnull(a.납입방법,'') = '' then b.납입주기 else a.납입방법 end)
					--,납입회차	= (case when isnull(a.납입회차,0) = 0 then b.납입회차 else a.납입회차 end)
					,납입보험료	= (case when isnull(a.납입보험료,0) = 0 then b.원보험료 else a.납입보험료 end)
					,환산보험료	= (case when isnull(a.환산보험료,0) = 0 then b.원보험료 else a.환산보험료 end)
					,최종납입월도	= (case when isnull(a.최종납입월도,'') = '' then b.최종납입월도 else a.최종납입월도 end)
					,최종납입일자	= (case when isnull(a.최종납입일자,'') = '' then b.최종납입일 else a.최종납입일자 end)
					,계약상태		= (case when isnull(a.계약상태,'') = '' then b.계약상태명 else a.계약상태 end)
					,계약상세상태	= (case when isnull(a.계약상세상태,'') = '' then b.계약상세상태 else a.계약상세상태 end)
			from	#tmp수수료 as a
			inner join 
					계약마스터2V as b (nolock) 
			on		a.제휴사 = b.보험사코드 
			and		a.증권번호 = b.증권번호
		end -- end of if~else
		-- 결과
		if @본부코드 = '0000000016'
		begin

			select	x.사원코드,y.사원명,y.직책 as 직책명,z.NM_CODE as 보험사명
					,x.증권번호,x.상품명,x.상품보종,x.계약일자,x.계약자,x.납입방법
					,x.납입회차,x.최종납입월도,x.최종납입일자,x.계약상태,x.계약상세상태,x.납입보험료,x.환산보험료
					,x.초회수수료,x.선지급수수료,x.유지수수료,x.증원수수료,x.환수수수료
					,x.초회수수료+x.선지급수수료+x.유지수수료+x.증원수수료 - ABS(x.환수수수료) as 수수료합계
					,y.본부명,y.지점명,y.센터명
			from	#tmp수수료 as x
			inner join 
					사원마스터V as y (nolock) 
			on		x.사원코드 = y.사원코드
			inner join 
					SY_HRCODE as z (nolock) 
			on		x.제휴사 = z.CD_CODE
			AND		Z.CL_CODE = 'IS01'
			order by x.계약일자,z.NM_CODE,x.증권번호
		end
		else 
		begin
			select	x.사원코드,y.사원명,y.직책 AS 직책명,z.NM_CODE AS 보험사명,x.증권번호,x.상품명,x.상품보종,x.계약일자,x.계약자,x.납입방법
					,x.납입회차,x.최종납입월도,x.최종납입일자,x.계약상태,x.계약상세상태,x.납입보험료,x.환산보험료,x.정산환산
					,x.초회수수료,x.유지수수료,x.환수수수료,x.부활수수료,x.본부장수수료,x.지점장수수료,x.팀장수수료
					,x.본부장환수수수료,x.지점장환수수수료,x.팀장환수수수료,x.본부장부활수수료,x.지점장부활수수료,x.팀장부활수수료
					
					,(x.초회수수료+x.유지수수료+x.부활수수료+x.본부장수수료+x.지점장수수료+x.팀장수수료+x.본부장부활수수료+x.지점장부활수수료+x.팀장부활수수료)
					 - (ABS(x.환수수수료)+ABS(x.본부장환수수수료)+ABS(x.지점장환수수수료)+ABS(x.팀장환수수수료)) as 수수료합계

					,y.본부명,y.지점명,y.센터명
			from	#tmp수수료 as x
			inner join 
					사원마스터V as y (nolock) 
			on		x.사원코드 = y.사원코드
			inner join 
					SY_HRCODE as z 
			on		x.제휴사 = z.CD_CODE
			and		z.CL_CODE = 'IS01'
			order by x.계약일자,z.NM_CODE,x.증권번호
		end -- end of if~else

	end --end of if:증번

END
