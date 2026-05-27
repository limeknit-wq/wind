/*
  정기보고서 - 1
   : 정기보고서_01_대리점현황
  2020.10.14
  IC,Kim

*/

-- P_리스크_정기보고서_01_대리점현황 's','2020','3'
-- P_리스크_정기보고서_01_대리점현황 'i','2020','3'
-- P_리스크_정기보고서_01_대리점현황 'g','',''

CREATE proc [dbo].[P_리스크_정기보고서_01_대리점현황]
@구분          varchar(1) = 'i',  -- i:생성, s:조회, g: 최종작업된년월
@기준년도      varchar(4) = '',
@기준분기      varchar(1) = '',
@작업사원      varchar(10)=''

as 
  set nocount on;

  declare @분기종료일 varchar(8)

  if @기준분기 = '1' set @분기종료일 = @기준년도+'0331'
  if @기준분기 = '2' set @분기종료일 = @기준년도+'0631'
  if @기준분기 = '3' set @분기종료일 = @기준년도+'0931'
  if @기준분기 = '4' set @분기종료일 = @기준년도+'1231'


 -- 법인보험대리점 관리

  if (@구분 = 'g') begin --- max 집계년월 --------------------------------------------------

	  SELECT TOP 1 MAX(A.년도) AS 최종년도, MAX(기준분기) AS 최종분기
	   FROM 리스크_정기보고서_01_대리점현황 AS B(nolock)
	   INNER JOIN
		(SELECT TOP 1 MAX(기준년도) AS 년도 FROM 리스크_정기보고서_01_대리점현황) AS A
	    ON A.년도 = B.기준년도
  end

  if (@구분 = 's') begin  -- 조회 ----------------------------------------------------------------
  
           declare @MSG varchar(100)
		   if not exists( select 1 from 리스크_정기보고서_01_대리점현황 (nolock)  where 기준년도 = @기준년도   and 기준분기 = @기준분기) 
			BEGIN
					SET @MSG = '[' + @기준년도 +  '-'+@기준분기+'분기] 아직 자료생성이 되지 않았습니다.';

					RAISERROR(@MSG,16,-1)
					RETURN
			END



        select  '' 기준년도, '' 기준분기, convert(varchar(10), count(*)) 사업단명,'' AS 지점명,  '' 지역, '' 지역코드, '' 주소, '' 연락처, '' 관리책임자, '' 책임자생년월일
		       , sum(소속설계사수) as 소속설계사수
			   , sum(유자격자수) as 유자격자수, '' 협회등록구분, '' 협회신고일, ''지점코드,'' 대표자, convert(varchar(30),sum( isnull((case when isnull(TM영업여부,'') ='Y' then 1 else 0 end),0)  )) TM영업여부
		   from 리스크_정기보고서_01_대리점현황(nolock)
		   where 기준년도 = @기준년도
		 	 and 기준분기 = @기준분기
		--	group by 기준년도, 기준분기,점포코드, 지점명 

        union all

		select  기준년도, 기준분기,  사업단명, 지점명, 지역, 지역코드, 주소, 연락처, 관리책임자, 책임자생년월일, 소속설계사수
			   , 유자격자수, 협회등록구분, 협회신고일, 지점코드, 대표자, isnull(TM영업여부,'') as TM영업여부 
		  from 리스크_정기보고서_01_대리점현황(nolock)
		  where 기준년도 = @기준년도
			and 기준분기 = @기준분기
  end
  
  if (@구분 ='i')  -- 집계생성. -----------------------------------------------------------------------------------
    begin
        
         -- 기자료 삭제.
         delete 리스크_정기보고서_01_대리점현황 where 기준년도 = @기준년도 and 기준분기 = @기준분기 

		  insert into 리스크_정기보고서_01_대리점현황(
						기준년도, 기준분기, 점포코드, 사업단명, 지점명, 지역, 지역코드, 주소, 연락처, 관리책임자, 책임자생년월일
					  , 소속설계사수, 유자격자수, 협회등록구분, 협회신고일, 지점코드, 대표자, TM영업여부, 등록사원코드, 등록일자
		  )

		  select @기준년도 기준년도, @기준분기 기준분기, 점포코드 , 사업단명, 점포명 as 지점명,b.NM_CODE 지역, 지역코드, 주소, 전화번호 as 연락처, 관리책임자, 책임자생년월일 
				 ,0 소속설계사수, 0 유자격자수, '' 협회등록구분, 협회신고일, 협회지점번호 as 지점코드, 협회등록지점장명 as 대표자, TM영업여부 
				 ,'ADMIN', getdate()
			from 점포마스터v a(nolock)
			left outer join SY_HRCODE b(nolock) on a.지역코드 = b.CD_CODE and b.CL_CODE ='IS20'
			where 점포분류 = '04'
			  and 협회등록유무 = 'T'
			  and ( isnull(a.협회폐쇄일,'') = '' or a.협회폐쇄일 > @분기종료일 )
			order by 순서3


			-- 1. 소속설계사수 -----------------------------------------------------------
			SELECT A.점포코드, COUNT(*) 소속설계사수
			INTO #TMP_소속설계사수
			FROM 리스크_정기보고서_01_대리점현황 A(NOLOCK)
			INNER JOIN
				사원마스터V_상세 B 
			ON A.지점코드 = B.협회지점번호 
			WHERE A.기준년도 = @기준년도
			AND A.기준분기 = @기준분기
	--		AND B.사원구분 IN('001','002')  -- 영업사원
			AND B.재직구분 NOT IN ('002', '101')  -- 위촉자
			AND (ISNULL(손보협회등록일자,'')  <> ''
			OR ISNULL(생보협회등록일자,'') <> ''
			OR ISNULL(협회고유번호,'') <> '')
			AND (ISNULL(손보협회말소일자,'') = ''
			OR ISNULL(생보협회말소일자,'') = '')
			GROUP BY A.점포코드 

			UPDATE A 
			SET 소속설계사수 = B.소속설계사수
			FROM  리스크_정기보고서_01_대리점현황 A
			INNER JOIN 
				#TMP_소속설계사수 B 
			ON A.점포코드 = B.점포코드 
			WHERE A.기준년도 = @기준년도
			AND A.기준분기 = @기준분기

			-- 2. 유자격자수 -----------------------------------------------------------
			 select a.점포코드, count(*) 유자격자수
			  into #tmp_유자격자수
			 from 리스크_정기보고서_01_대리점현황 a(nolock)
			   inner join  사원마스터v_상세 b on a.지점코드 = b.협회지점번호   --a.점포코드 = b.직상점포코드 
			 where a.기준년도 = @기준년도
				 and a.기준분기 = @기준분기 
			
				AND B.재직구분 NOT IN ('002', '101')  -- 위촉자
				AND (ISNULL(손보협회등록일자,'')  <> ''
				OR ISNULL(생보협회등록일자,'') <> ''
				OR ISNULL(협회고유번호,'') <> '')
				AND (ISNULL(손보협회말소일자,'') = ''
				OR ISNULL(생보협회말소일자,'') = '')

			   and ( isnull(b.생보사자격,'') ='01' or  isnull(b.손보사자격,'') = '01')  -- 01:유자격
			 group by a.점포코드 

			UPDATE A 
			SET 유자격자수 = B.유자격자수
			FROM  리스크_정기보고서_01_대리점현황 A
			INNER JOIN #TMP_유자격자수 B ON A.점포코드 = B.점포코드 
			WHERE A.기준년도 = @기준년도
			AND A.기준분기 = @기준분기

  end	    


/*
	create table 리스크_정기보고서_01_대리점현황(
	기준년도            varchar(4) not null,
	기준분기			varchar(1) not null,
	점포코드            varchar(10) not null,
	지점명				varchar(100) null,
	지역				varchar(20) null,
	지역코드			varchar(2) null,
	주소				varchar(200) null,
	연락처				varchar(30) null,
	관리책임자		    varchar(30) null,
	책임자생년월일		varchar(10) null,
	소속설계사수        int default 0,
	유자격자수          int default 0,
	협회등록구분        varchar(20) null,
	협회신고일          varchar(10) null,
	지점코드            varchar(20) null,
	대표자              varchar(50) null,
	TM영업여부          varchar(1) null,
	등록사원코드        varchar(10) not null,
	등록일자            datetime default getdate(),
	primary key(기준년도, 기준분기, 점포코드)
	)
	*/