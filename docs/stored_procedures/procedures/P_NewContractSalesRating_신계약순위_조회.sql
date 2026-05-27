-- =============================================
-- Author:		오종민
-- Create date: 2016.08.23
-- Description:	신계약 순위(속보) - 조회

-- exec P_NewContractSalesRating_신계약순위_조회 '장기', '지사별', '', '20160901', '20160930', '월납P', '접수'
-- exec P_NewContractSalesRating_신계약순위_조회 '장기', '지사별', '', '20160701', '20160731', '월납환산P', '접수'
-- exec P_NewContractSalesRating_신계약순위_조회 '장기', '지사별', '', '20160701', '20160731', '환산성적', '접수'
-- exec P_NewContractSalesRating_신계약순위_조회 '장기', '지사별', '', '20160701', '20160731', '유실적', '접수'

-- exec P_NewContractSalesRating_신계약순위_조회 '장기', '지점별', '', '20160701', '20160731', '월납P', '접수'
-- exec P_NewContractSalesRating_신계약순위_조회 '장기', 'FP별', '', '20161101', '20161130', '월납P', '접수', '214302', '99001'
-- =============================================
CREATE PROCEDURE [dbo].[P_NewContractSalesRating_신계약순위_조회](
	@계약구분		varchar(10)	= ''
	, @단위구분		varchar(10)	= ''
	, @보험사코드	varchar(10)	= ''
	, @조회시작일자	varchar(8)	= ''
	, @조회종료일자	varchar(8)	= ''
	, @순위구분		varchar(10)	= ''
	, @접수상태		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
	, @권한			varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n본부코드	varchar(10)
		, @n지사코드	varchar(10)
		, @n지점코드	varchar(10)

	select	@n본부코드		= isnull(본부, '')
			, @n지사코드	= isnull(지사, '')
			, @n지점코드	= isnull(지점, '')
	from	사원마스터v
	where	사원코드		= @사원코드

	select	@권한			= isnull(@권한, '06001')
	select	@보험사코드		= isnull(@보험사코드, '')
	select	@조회시작일자	= isnull(@조회시작일자, '00000000')
	select	@조회종료일자	= isnull(@조회종료일자, '99991231')

	-- 본사팀장, 본사팀원, 센터팀장, 시스템관리자, 대표이사, 대표이사(비상근), 고문, 감사(비상근), 사외이사, 자문위원
	if @권한 in ('00030', '00030', '', '00008', '00001', '00002', '00003', '00004', '00005', '00006')
	begin
		select	@n본부코드	= ''
		select	@n지사코드	= ''
		select	@n지점코드	= ''
	end
	-- 본부장, 본부사무국장
	else if @권한 in ('02001', '02003')
	begin
		select	@n본부코드	= ''
		select	@n지사코드	= ''
		select	@n지점코드	= ''
	end
	-- 지사장, 지사총무, 지사관리자
	else if @권한 in ('04001', '04007', '04004')
	begin
		select	@n지점코드	= ''
	end

	-- FP팀장, FP 아닌경우..
	if @권한 not in ('06001', '99001')
	begin
		select	@사원코드	= ''
	end


	if @계약구분 = '장기'
	begin
		-- 장기 신계약 기초자료 생성
		select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.단축본부명 as 본부명, b.지사명, b.지점명
				, 1 as 건수, isnull(a.월납P, 0) as 월납P, isnull(a.월납환산P, 0) as 월납환산P, isnull(a.환산보험료, 0) as 환산성적
				, b.사원코드, b.사원명, b.직책
				, c.협회등록일자 as 생보등록일자, d.협회등록일자 as 손보등록일자
		into	#계약_장기신계약업로드
		from	계약_장기신계약업로드 as a(nolock)
				left outer join 사원마스터v as b
				on a.모집인사원코드 = b.사원코드

				left outer join 점포마스터 as org
				on b.점포코드 = org.점포코드
				and left(org.과거조직코드, 4) not in ('A000','A001','A002','A003','A901','A902','A903','A904')

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력
					where	협회구분 = 'H01'
					group by 사원코드
				) as c
				on b.사원코드 = c.사원코드

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력
					where	협회구분 = 'H02'
					group by 사원코드
				) as d
				on b.사원코드 = d.사원코드

				left outer join SY_HRCODE as s1
				on s1.CL_CODE = 'IS01'
				and s1.CD_CODE = a.보험사코드
		where	a.보험사코드 like @보험사코드 + '%'
		and		a.계약일자 between @조회시작일자 and @조회종료일자
		and		a.접수상태 = @접수상태
		and     isnull(a.계약상태,'') in ('','C01') 
		and		b.본부 <> '0000000010'
		and		b.본부 like @n본부코드 + '%'
		and		b.지사 like @n지사코드 + '%'
		and		b.지점 like @n지점코드 + '%'

		if @단위구분 = '지사별'
		begin
			select	본부코드, 지사코드, 본부명, 지사명
					, sum(건수) as 건수, sum(월납P) as 월납P, sum(월납환산P) as 월납환산P, sum(환산성적) as 환산성적
			into	#계약_장기신계약업로드_지사별
			from	#계약_장기신계약업로드
			group by 본부코드, 지사코드, 본부명, 지사명

			if @순위구분 = '월납P'
			begin
				select	top 30 본부코드, 지사코드, 본부명, 지사명, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_지사별
				order by 월납P desc, 환산성적 desc, 건수 desc
			end -- end of if @순위구분 = '월납P'

			if @순위구분 = '월납환산P'
			begin
				select	top 30 본부코드, 지사코드, 본부명, 지사명, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_지사별
				order by 월납환산P desc, 환산성적 desc, 건수 desc
			end -- end of if @순위구분 = '월납환산P'

			if @순위구분 = '환산성적'
			begin
				select	top 30 본부코드, 지사코드, 본부명, 지사명, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_지사별
				order by 환산성적 desc, 월납P desc, 건수 desc
			end -- end of if @순위구분 = '환산성적'

			if @순위구분 = '유실적'
			begin
				select	top 30 본부코드, 지사코드, 본부명, 지사명, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_지사별
				order by 건수 desc, 환산성적 desc, 월납P desc
			end -- end of if @순위구분 = '유실적'
		end -- end of if @단위구분 = '지사별'

		if @단위구분 = '지점별'
		begin
			select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
					, sum(건수) as 건수, sum(월납P) as 월납P, sum(월납환산P) as 월납환산P, sum(환산성적) as 환산성적
			into	#계약_장기신계약업로드_지점별
			from	#계약_장기신계약업로드
			group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명

			if @순위구분 = '월납P'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_지점별
				order by 월납P desc, 환산성적 desc, 건수 desc
			end -- end of if @순위구분 = '월납P'

			if @순위구분 = '월납환산P'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_지점별
				order by 월납환산P desc, 환산성적 desc, 건수 desc
			end -- end of if @순위구분 = '월납환산P'

			if @순위구분 = '환산성적'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_지점별
				order by 환산성적 desc, 월납P desc, 건수 desc
			end -- end of if @순위구분 = '환산성적'

			if @순위구분 = '유실적'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_지점별
				order by 건수 desc, 환산성적 desc, 월납P desc
			end -- end of if @순위구분 = '유실적'
		end -- end of if @단위구분 = '지점별'

		if @단위구분 = 'FP별'
		begin
			select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
					, 사원코드, 사원명, 직책, 생보등록일자, 손보등록일자
					, sum(건수) as 건수, sum(월납P) as 월납P, sum(월납환산P) as 월납환산P, sum(환산성적) as 환산성적
			into	#계약_장기신계약업로드_FP별
			from	#계약_장기신계약업로드
			group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 사원코드, 사원명, 직책, 생보등록일자, 손보등록일자

			if @순위구분 = '월납P'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
						, 사원코드, 사원명, 직책, 생보등록일자, 손보등록일자
						, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_FP별
				order by 월납P desc, 환산성적 desc, 건수 desc
			end -- end of if @순위구분 = '월납P'

			if @순위구분 = '월납환산P'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
						, 사원코드, 사원명, 직책, 생보등록일자, 손보등록일자
						, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_FP별
				order by 월납환산P desc, 환산성적 desc, 건수 desc
			end -- end of if @순위구분 = '월납환산P'

			if @순위구분 = '환산성적'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
						, 사원코드, 사원명, 직책, 생보등록일자, 손보등록일자
						, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_FP별
				order by 환산성적 desc, 월납P desc, 건수 desc
			end -- end of if @순위구분 = '환산성적'

			if @순위구분 = '유실적'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
						, 사원코드, 사원명, 직책, 생보등록일자, 손보등록일자
						, 건수, 월납P, 월납환산P, 환산성적
				from	#계약_장기신계약업로드_FP별
				order by 건수 desc, 환산성적 desc, 월납P desc
			end -- end of if @순위구분 = '유실적'
		end -- end of if @단위구분 = 'FP별'
	end -- end of if @계약구분 = '장기'


	if @계약구분 = '자동차'
	begin
		-- 자동차 신계약 기초자료 생성
		select	b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.단축본부명 as 본부명, b.지사명, b.지점명
				, 1 as 건수, isnull(a.보험료, 0) as 보험료
				, b.사원코드, b.사원명, b.직책
				, c.협회등록일자 as 생보등록일자, d.협회등록일자 as 손보등록일자
		into	#계약_자동차신계약업로드
		from	계약_자동차신계약업로드 as a
				left outer join 사원마스터v as b
				on a.모집사원코드 = b.사원코드

				left outer join 점포마스터 as org
				on b.점포코드 = org.점포코드
				and left(org.과거조직코드, 4) not in ('A000','A001','A002','A003','A901','A902','A903','A904')

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력
					where	협회구분 = 'H01'
					group by 사원코드
				) as c
				on b.사원코드 = c.사원코드

				left outer join (
					select	사원코드, max(협회등록일자) as 협회등록일자
					from	사원_생손보협회등록말소이력
					where	협회구분 = 'H02'
					group by 사원코드
				) as d
				on b.사원코드 = d.사원코드

				left outer join SY_HRCODE as s1
				on s1.CL_CODE = 'IS01'
				and s1.CD_CODE = a.보험사코드
		where	a.보험사코드 like @보험사코드 + '%'
		and		a.영수일자 between @조회시작일자 and @조회종료일자
		and		b.본부 <> '0000000010'
		and		b.본부 like @n본부코드 + '%'
		and		b.지사 like @n지사코드 + '%'
		and		b.지점 like @n지점코드 + '%'

		if @단위구분 = '지사별'
		begin
			select	본부코드, 지사코드, 본부명, 지사명
					, sum(건수) as 건수, sum(보험료) as 보험료
			into	#계약_자동차신계약업로드_지사별
			from	#계약_자동차신계약업로드
			group by 본부코드, 지사코드, 본부명, 지사명

			if @순위구분 = '보험료'
			begin
				select	top 30 본부코드, 지사코드, 본부명, 지사명, 건수, 보험료
				from	#계약_자동차신계약업로드_지사별
				order by 보험료 desc, 건수 desc
			end -- end of if @순위구분 = '보험료'

			if @순위구분 = '유실적'
			begin
				select	top 30 본부코드, 지사코드, 본부명, 지사명, 건수, 보험료
				from	#계약_자동차신계약업로드_지사별
				order by 건수 desc, 보험료 desc
			end -- end of if @순위구분 = '유실적'
		end -- end of if @단위구분 = '지사별'

		if @단위구분 = '지점별'
		begin
			select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
					, sum(건수) as 건수, sum(보험료) as 보험료
			into	#계약_자동차신계약업로드_지점별
			from	#계약_자동차신계약업로드
			group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명

			if @순위구분 = '보험료'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 보험료
				from	#계약_자동차신계약업로드_지점별
				order by 보험료 desc, 건수 desc
			end -- end of if @순위구분 = '보험료'

			if @순위구분 = '유실적'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 건수, 보험료
				from	#계약_자동차신계약업로드_지점별
				order by 건수 desc, 보험료 desc
			end -- end of if @순위구분 = '유실적'
		end -- end of if @단위구분 = '지점별'

		if @단위구분 = 'FP별'
		begin
			select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
					, 사원코드, 사원명, 직책, 생보등록일자, 손보등록일자
					, sum(건수) as 건수, sum(보험료) as 보험료
			into	#계약_자동차신계약업로드_FP별
			from	#계약_자동차신계약업로드
			group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 사원코드, 사원명, 직책, 생보등록일자, 손보등록일자

			if @순위구분 = '보험료'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
						, 사원코드, 사원명, 직책, 생보등록일자, 손보등록일자
						, 건수, 보험료
				from	#계약_자동차신계약업로드_FP별
				order by 보험료 desc, 건수 desc
			end -- end of if @순위구분 = '보험료'

			if @순위구분 = '유실적'
			begin
				select	top 30 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
						, 사원코드, 사원명, 직책, 생보등록일자, 손보등록일자
						, 건수, 보험료
				from	#계약_자동차신계약업로드_FP별
				order by 건수 desc, 보험료 desc
			end -- end of if @순위구분 = '유실적'
		end -- end of if @단위구분 = 'FP별'
	end -- end of if @계약구분 = '자동차'
END

