
/*
  설명 : 입사신청서에서 사번을 부여받은후, (도입가망고객) => 협회등록이 3개월내에 되지 않으면, 자동퇴사처리시킴.
  작성자 : IC,kim
  작성일 : 2016.12.04
*/

-- P_도입가망고객_자동퇴사처리 's'
-- 검색조건 : 몇개월 이상자,
-- 버튼,  자동퇴사처리(u)

CREATE proc [dbo].[P_AutoResignationPgm_도입가망고객_자동퇴사처리]
 @구분  varchar(1)='s'
 ,@점포코드 VARCHAR(10) = ''
 ,@사원코드 VARCHAR(10) = ''
 ,@시작일자 VARCHAR(8) = ''
 ,@종료일자 VARCHAR(8) = ''
as
 set nocount on;

select a.사원코드,a.사원명,a.권한명,a.단축본부명 as 본부명,a.지사명,a.지점명,a.팀명,
       b.승인처리일자,c.협회등록일자 생보협회등록일자,d.협회등록일자 손보협회등록일자,a.퇴직일자,a.재직여부	 
  into #tmp_자동퇴사처리자  -- drop table #tmp_자동퇴사처리자
  from 사원마스터v a with(nolock)
    inner join 사원_입사신청서요청 b on a.사원코드 = b.입사자발급사원번호
	left outer join 사원_생손보협회등록말소이력 c on a.사원코드 = c.사원코드 and c.협회구분 ='H01'
	left outer join 사원_생손보협회등록말소이력 d on a.사원코드 = d.사원코드 and d.협회구분 ='H02' 
 where a.직책코드 ='Z01' -- 도입가망고객
   and b.처리상태 in ('04','B')  -- 04:신전산 본사승인,  B:구전산 승인 
   and isnull(c.협회등록일자,'') = ''
   and isnull(d.협회등록일자,'') = ''
   and a.퇴직여부 ='F'

  
  if @구분 = 's' begin  -- 사번발급후, 생손보 등록안된 리스트, 
	select b.*, datediff(MONTH,승인처리일자,getdate() ) 승인이후개월수 
	from	사원마스터 a with(nolock)
			inner join #tmp_자동퇴사처리자 b on a.사원코드 = b.사원코드 
			inner join F_ORG_TopDown_현시점(@점포코드) C ON A.직상점포 =C.점포코드 
	where	a.사원코드 like @사원코드 +'%'


	--where 
  end

  else if @구분 = 'g' begin  -- 자동 퇴직처리된 리스트...
   
      select  a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명,  a.사원코드, a.사원명, a.직책, a.입사일자, a.재직여부, a.퇴직일자, a.자동퇴사처리일, a.협회등록상태
	  from 사원마스터v a with(nolock)
			inner join F_ORG_TopDown_현시점(@점포코드) C ON A.점포코드 =C.점포코드 
	where	a.사원코드 like @사원코드 +'%'
	and		isnull(자동퇴사처리일 ,'') <> ''
	and		a.자동퇴사처리일 between @시작일자 and @종료일자
	 
  end

  else if @구분 ='u' begin    
   
		--사용자 권한그룹 퇴사처리
		UPDATE  SY
		SET 
				SY.YN_USE       = 'F' 
		,       SY.NO_MODIST    = 'BATCH' 
		,       SY.DT_MODIFY    = GETDATE()

		-- SELECT  SY.*
		FROM    SY_SYSUSER$$                  SY
				LEFT OUTER JOIN 사원마스터   HU  ON  SY.NO_EMP = HU.사원코드
		WHERE
		-- 제외자
				HU.사원코드                   NOT IN ( '203739', '207378', '201378' )
		-- 직책코드:도입가망고객
		AND     HU.직책코드                = 'Z01'
		-- 권한코드(SY00) :도입가망고객, 입사예정자
		AND     SY.CD_AUTHORITY             IN ( '99008', '99002' ) 
		-- 퇴직여부:미퇴사자
		AND     ISNULL( HU.퇴직여부, 'F' ) = 'F'
		-- 입사일자가 3개월 이상인자는 삭제대상
		AND     HU.입사일자                 <= CONVERT( NVARCHAR(8), DATEADD( MONTH, -3, GETDATE() ), 112 )
		-- 협회미등록자
		AND     NOT EXISTS                  (
											SELECT  1
											FROM    사원_생손보협회등록말소이력        --IS_JOINCODE   사용인코드 대신 협회등록 이력으로
											WHERE   사원코드 = HU.사원코드
											)
		;

	   -- 사원마스터 처리
		update HU
			 set 퇴직일자 = convert(varchar(8), getdate(),112), 
				 퇴직여부 = 'T',
				 자동퇴사처리일 = convert(varchar(8), getdate(),112),
				 수정사원코드 = 'BATCH',
				 수정일자 = GETDATE()
	   FROM    사원마스터$$                   HU
				LEFT OUTER JOIN SY_SYSUSER  SY  ON  HU.사원코드 = SY.NO_EMP 
		WHERE 
				HU.사원코드                   NOT IN ( '203739', '207378', '201378' )
			 
		AND     HU.직책코드                = 'Z01'

		-- 권한코드(SY00) :도입가망고객, 입사예정자
		AND     SY.CD_AUTHORITY             IN ( '99008', '99002' )
	 
		-- 퇴직여부:미퇴사자
		AND     ISNULL( HU.퇴직여부, 'F' ) = 'F'

		-- 입사일자가 3개월 이상인자는 삭제대상
		AND     HU.입사일자                 <= CONVERT( NVARCHAR(8), DATEADD( MONTH, -3, GETDATE() ), 112 )

		-- 협회미등록자
		AND     NOT EXISTS                  (
											SELECT  1
											FROM    사원_생손보협회등록말소이력        --IS_JOINCODE   사용인코드 대신 협회등록 이력으로
											WHERE   1=1
											AND     사원코드 = HU.사원코드
											)
		; 
 end
