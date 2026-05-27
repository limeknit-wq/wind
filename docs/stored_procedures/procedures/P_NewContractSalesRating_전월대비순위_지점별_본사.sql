-- =============================================
-- Author:		오종민
-- Create date: 2016.12.02
-- Description:	신계약 순위(속보) - 지점별 조회

-- exec P_NewContractSalesRating_전월대비순위_지점별_본사 '장기', '', '201610', '월납P', '접수'
-- exec P_NewContractSalesRating_전월대비순위_지점별_본사 '장기', '', '201610', '월납환산P', '접수'
-- exec P_NewContractSalesRating_전월대비순위_지점별_본사 '장기', '', '201610', '환산성적', '접수'
-- exec P_NewContractSalesRating_전월대비순위_지점별_본사 '장기', '', '201610', '유실적', '접수'
-- =============================================
CREATE PROCEDURE [dbo].[P_NewContractSalesRating_전월대비순위_지점별_본사](
	@계약구분		varchar(10)	= ''
	, @보험사코드	varchar(10)	= ''
	, @업적년월		varchar(6)	= ''
	, @순위구분		varchar(10)	= ''
	, @접수상태		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''

)
AS

declare @전월			VARCHAR(10)

BEGIN
	SET NOCOUNT ON;

	select	@보험사코드		= isnull(@보험사코드, '')
	SELECT	@전월			= SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);

	if @계약구분 = '장기'
	begin
		--업적년월 장기 신계약 기초자료 생성
		select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.단축본부명 as 본부명, b.지사명, b.지점명
				, 1 as 건수--, isnull(a.월납P, 0) as 월납P, isnull(a.월납환산P, 0) as 월납환산P, isnull(a.환산보험료, 0) as 환산성적
				, (CASE WHEN 납입방법 = '월납' THEN  
			               CASE WHEN @접수상태='정산' THEN isnull(정산_월납P, 0) ELSE 월납P END
                    ELSE 0 END) 월납P
				, convert(numeric(18, 0), case when @접수상태 = '정산' then a.정산_월납환산P else a.월납환산P end) as 월납환산P
				, convert(numeric(18, 0), case when @접수상태 = '정산' then a.정산_환산성적 else a.환산보험료 end) as 환산성적
				, b.사원코드, b.사원명, b.직책
				, c.협회등록일자 as 생보등록일자, d.협회등록일자 as 손보등록일자
		into	#계약_장기신계약업로드_업적년월
		from	계약_장기신계약업로드 as a (nolock)
				left outer join 사원마스터v as b
				on a.모집인사원코드 = b.사원코드

			 

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력 (nolock)
					where	협회구분 = 'H01'
					group by 사원코드
				) as c
				on b.사원코드 = c.사원코드

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력 (nolock)
					where	협회구분 = 'H02'
					group by 사원코드
				) as d
				on b.사원코드 = d.사원코드
		where	a.보험사코드 like @보험사코드 + '%'
		and		LEFT(a.계약일자,6) = @업적년월

		and		case when @접수상태 = '접수' then '1' else a.접수상태 end
			=	case when @접수상태 = '접수' then '1' else @접수상태 end

		and		b.본부 <> '0000000010'
		and		b.지점 not in ('0000000020','0000000023','0000000024','0000000033','0000000896','0000000897','0000000915','0000000916','0000000917','0000000920','0000000921','0000000922')
		
		--전월 장기 신계약 기초자료 생성
		select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.단축본부명 as 본부명, b.지사명, b.지점명
				, 1 as 건수--, isnull(a.월납P, 0) as 월납P, isnull(a.월납환산P, 0) as 월납환산P, isnull(a.환산보험료, 0) as 환산성적
				, (CASE WHEN 납입방법 = '월납' THEN  
			               CASE WHEN @접수상태='정산' THEN isnull(정산_월납P, 0) ELSE 월납P END
                    ELSE 0 END) 월납P
				, convert(numeric(18, 0), case when @접수상태 = '정산' then a.정산_월납환산P else a.월납환산P end) as 월납환산P
				, convert(numeric(18, 0), case when @접수상태 = '정산' then a.정산_환산성적 else a.환산보험료 end) as 환산성적
				, b.사원코드, b.사원명, b.직책
				, c.협회등록일자 as 생보등록일자, d.협회등록일자 as 손보등록일자
		into	#계약_장기신계약업로드_전월
		from	계약_장기신계약업로드 as a (nolock)
				left outer join 사원마스터v as b
				on a.모집인사원코드 = b.사원코드

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력 (nolock)
					where	협회구분 = 'H01'
					group by 사원코드
				) as c
				on b.사원코드 = c.사원코드

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력 (nolock)
					where	협회구분 = 'H02'
					group by 사원코드
				) as d
				on b.사원코드 = d.사원코드
		where	a.보험사코드 like @보험사코드 + '%'
		and		LEFT(a.계약일자,6) = @전월

		and		case when @접수상태 = '접수' then '1' else a.접수상태 end
			=	case when @접수상태 = '접수' then '1' else @접수상태 end

		and		b.본부 <> '0000000010'
		and		b.지점 not in ('0000000020','0000000023','0000000024','0000000033','0000000896','0000000897','0000000915','0000000916','0000000917','0000000920','0000000921','0000000922')

		-- 업적년월  장기 신계약 지사별 임시 Data 집계
		select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
				, sum(건수) as 건수, sum(월납P) as 월납P, sum(월납환산P) as 월납환산P, sum(환산성적) as 환산성적
		into	#계약_장기신계약업로드_지점별_업적임시
		from	#계약_장기신계약업로드_업적년월
		group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명

		-- 전월 장기 신계약 지사별 임시 Data 집계
		select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
				, sum(건수) as 건수, sum(월납P) as 월납P, sum(월납환산P) as 월납환산P, sum(환산성적) as 환산성적
		into	#계약_장기신계약업로드_지점별_전월임시
		from	#계약_장기신계약업로드_전월
		group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명


		-- 장기 신계약 지사별 Data 집계
		select	A.본부코드, A.지사코드, A.지점코드, A.본부명, A.지사명, A.지점명
				, sum(ISNULL(A.건수,0))-SUM(ISNULL(B.건수,0)) as 건수
				, sum(ISNULL(A.월납P,0))-sum(ISNULL(B.월납P,0)) as 월납P
				, sum(ISNULL(A.월납환산P,0))-sum(ISNULL(B.월납환산P,0)) as 월납환산P
				, sum(ISNULL(A.환산성적,0))-sum(ISNULL(B.환산성적,0)) as 환산성적
		into	#계약_장기신계약업로드_지점별
		from	#계약_장기신계약업로드_지점별_업적임시	A
				full JOIN #계약_장기신계약업로드_지점별_전월임시 B	ON A.본부코드 = B.본부코드 and a.지사코드 = b.지사코드
		group by A.본부코드, A.지사코드, A.지점코드, A.본부명, A.지사명, A.지점명

		if @순위구분 = '월납P'
		begin
			select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 월납P, 월납환산P, 환산성적
			from	#계약_장기신계약업로드_지점별
			order by 월납P desc, 환산성적 desc, 건수 desc
		end -- end of if @순위구분 = '월납P'

		if @순위구분 = '월납환산P'
		begin
			select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 월납P, 월납환산P, 환산성적
			from	#계약_장기신계약업로드_지점별
			order by 월납환산P desc, 환산성적 desc, 건수 desc
		end -- end of if @순위구분 = '월납환산P'

		if @순위구분 = '환산성적'
		begin
			select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 월납P, 월납환산P, 환산성적
			from	#계약_장기신계약업로드_지점별
			order by 환산성적 desc, 월납P desc, 건수 desc
		end -- end of if @순위구분 = '환산성적'

		if @순위구분 = '유실적'
		begin
			select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 월납P, 월납환산P, 환산성적
			from	#계약_장기신계약업로드_지점별
			order by 건수 desc, 환산성적 desc, 월납P desc
		end -- end of if @순위구분 = '유실적'
	end -- end of if @계약구분 = '장기'


	if @계약구분 = '자동차'
	begin
		--업적년월 자동차 신계약 기초자료 생성
		select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.단축본부명 as 본부명, b.지사명, b.지점명
				, 1 as 건수, isnull(a.보험료, 0) as 보험료
				, b.사원코드, b.사원명, b.직책
				, c.협회등록일자 as 생보등록일자, d.협회등록일자 as 손보등록일자
		into	#계약_자동차신계약업로드_업적년월
		from	계약_자동차신계약업로드 as a
				left outer join 사원마스터v as b
				on a.모집사원코드 = b.사원코드

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력 (nolock)
					where	협회구분 = 'H01'
					group by 사원코드
				) as c
				on b.사원코드 = c.사원코드

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력 (nolock)
					where	협회구분 = 'H02'
					group by 사원코드
				) as d
				on b.사원코드 = d.사원코드
		where	a.보험사코드 like @보험사코드 + '%'
		and		LEFT(a.영수일자,6) = @업적년월
		and		b.본부 <> '0000000010'
		and		b.지점 not in ('0000000020','0000000023','0000000024','0000000033','0000000896','0000000897','0000000915','0000000916','0000000917','0000000920','0000000921','0000000922')

		--전월 동차 신계약 기초자료 생성
		select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.단축본부명 as 본부명, b.지사명, b.지점명
				, 1 as 건수, isnull(a.보험료, 0) as 보험료
				, b.사원코드, b.사원명, b.직책
				, c.협회등록일자 as 생보등록일자, d.협회등록일자 as 손보등록일자
		into	#계약_자동차신계약업로드_전월
		from	계약_자동차신계약업로드 as a
				left outer join 사원마스터v as b
				on a.모집사원코드 = b.사원코드

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력 (nolock)
					where	협회구분 = 'H01'
					group by 사원코드
				) as c
				on b.사원코드 = c.사원코드

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력 (nolock)
					where	협회구분 = 'H02'
					group by 사원코드
				) as d
				on b.사원코드 = d.사원코드
		where	a.보험사코드 like @보험사코드 + '%'
		and		LEFT(a.영수일자,6) = @전월
		and		b.본부 <> '0000000010'
		and		b.지점 not in ('0000000020','0000000023','0000000024','0000000033','0000000896','0000000897','0000000915','0000000916','0000000917','0000000920','0000000921','0000000922')

		-- 업적 자동차 신계약 지사별 임시 Data 집계
		select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
				, sum(건수) as 건수, sum(보험료) as 보험료
		into	#계약_자동차신계약업로드_지점별_업적임시
		from	#계약_자동차신계약업로드_업적년월
		group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명

		-- 전월 자동차 신계약 지사별 임시 Data 집계
		select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
				, sum(건수) as 건수, sum(보험료) as 보험료
		into	#계약_자동차신계약업로드_지점별_전월임시
		from	#계약_자동차신계약업로드_전월
		group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명


		-- 자동차 신계약 지사별 Data 집계
		select	A.본부코드, A.지사코드, A.지점코드, A.본부명, A.지사명, A.지점명
				, sum(ISNULL(A.건수,0))	-sum(ISNULL(B.건수,0)) as 건수
				, sum(ISNULL(A.보험료,0))-sum(ISNULL(B.보험료,0)) as 보험료
		into	#계약_자동차신계약업로드_지점별
		from	#계약_자동차신계약업로드_지점별_업적임시 A
				full JOIN	#계약_자동차신계약업로드_지점별_전월임시 B ON A.본부코드 = B.본부코드 and a.지사코드 = b.지사코드
		group by A.본부코드, A.지사코드, A.지점코드, A.본부명, A.지사명, A.지점명

		if @순위구분 = '보험료'
		begin
			select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 보험료
			from	#계약_자동차신계약업로드_지점별
			order by 보험료 desc, 건수 desc
		end -- end of if @순위구분 = '보험료'

		if @순위구분 = '유실적'
		begin
			select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 보험료
			from	#계약_자동차신계약업로드_지점별
			order by 건수 desc, 보험료 desc
		end -- end of if @순위구분 = '유실적'
	end -- end of if @계약구분 = '자동차'
END

