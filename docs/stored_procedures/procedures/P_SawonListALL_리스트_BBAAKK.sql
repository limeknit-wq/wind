
CREATE PROC [dbo].[P_SawonListALL_리스트_BBAAKK]
/*========================================================*/
-- 작성일	:	2017.06.16
-- 작성자	:	IC,Kim
-- 설명		:	사원 전체 리스트
-- 변경이력	:	2016.09.22 지사용 추가 : 계좌정보 제거

-- EXEC P_SawonListALL_리스트 'ALL','0000000001','','','','','위촉일자','20170101','20172131',''
-- select * from 사원마스터 where 점포코드 = '0000000286'
--select * from [dbo].[F_ORG_TopDown_현시점]('0000000987')
-- ,N'ALL',N'0000000001',NULL,NULL,NULL,NULL,N'위촉일자',N'20000101',N'20171010',N'위촉'

/*========================================================*/
 @GB				AS  NVARCHAR(4)
,@점포코드			AS	NVARCHAR(10)
,@사원명              as nvarchar(30)
,@사원코드            as varchar(10)
,@직책코드          as nvarchar(10)
,@권한코드          as nvarchar(10)
,@위해촉일         as  nvarchar(20) -- 위촉일자, 해촉일자
,@시작일자         as varchar(8)
,@종료일자         as varchar(8)
,@재직구분        as varchar(20)	-- 위촉, 해촉	
AS
SET ANSI_WARNINGS OFF
 
 

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
 

	DECLARE @YYYY1      AS  NVARCHAR(4)
    ,       @YYYY2      AS  NVARCHAR(4)
	 
	 
	create table #tmp_결과(
	 사원명         varchar(50) ,
	 사원코드       varchar(10) ,
	 본부           varchar(50) ,
	 지사			varchar(50) ,
	 지점			varchar(50) ,
	 팀			    varchar(50) ,
	 직책코드       varchar(50) ,
	 직책           varchar(50) ,
	 권한명		    varchar(50) ,
	 권한코드 		varchar(50) ,
	 재직여부		varchar(50) ,
	 최종조직변경일 varchar(10) ,
	 입사일자       varchar(10) ,
	 위촉일자       varchar(10) ,   
	 해촉일자       varchar(10) ,
	 퇴직일자       varchar(10) ,
	 재직구분명     varchar(50) ,
	 재직구분상세   varchar(50) ,
	 주민번호       varchar(50) ,
	 휴대폰1        varchar(50) ,
	 휴대폰2        varchar(50) ,
	 휴대폰3        varchar(50) ,
	 이메일         varchar(100) ,
	 현주소우편번호 varchar(50) ,
	 현주소1         varchar(300) ,
	 현주소2         varchar(300),
	 계좌번호       varchar(50) ,
	 은행코드       varchar(50) ,
	 예금주         varchar(50) ,
	 협회지점번호   varchar(50),
	 순서3          numeric(18,0),
	 생보자격       varchar(5),
	 손보자격       varchar(5),
	 위촉차월       int,
	  MLK사번       varchar(50),
	  분급대상  varchar(30),
	  분급시작년월  varchar(6),
	  분급종료년월  varchar(6)
	)
	  
	--	IF @GB = 'ALL'
	--		BEGIN

			    -- drop table #tmp_사원리스트
				SELECT
					A.사원명,
					A.사원코드,
					DT.본부명 	  AS 본부,
					DT.지사명	  AS 지사,
					DT.지점명	  AS 지점,
					DT.팀명		  AS 팀,
					ISNULL(A.직책코드,'')				AS 직책코드,
					A.직책,
					A.권한코드, 
					A.권한명,
					A.재직여부,
				    A.최종조직변경일,
					A.입사일자,
					A.위촉일자,
					A.해촉일자,
					A.퇴직일자,
					A.재직구분명,
					hr.NM_CODE as 재직구분상세,
					A.주민번호,
					A.휴대폰1,
					A.휴대폰2,
					A.휴대폰3,
					case when A.이메일 ='@metlifefs.co.kr' then '' else A.이메일 end 이메일,
					A.현주소우편번호,
					A.현주소1,
					A.현주소2,					
					H.계좌번호,
					H.은행코드,
					H.예금주,
					'' 협회지점번호,
					DT.순서3 ,
					A.생보사자격,
					A.손보사자격,
					A.위촉차월수 as 위촉차월,
					s1.사용인코드 as MLK사번,
					B1.분급대상,
					B1.시작년월 as 분급시작년월,
					B1.종료년월 as 분급종료년월
                into #tmp_사원리스트  
				FROM 사원마스터v A (NOLOCK) 
					INNER JOIN F_ORG_TopDown(@점포코드) DT ON A.직상점포코드 = DT.점포코드
					
					LEFT OUTER JOIN 사원_계좌정보 H (NOLOCK) ON A.사원코드 = H.사원코드 AND H.계좌구분 = '01' AND H.종료일자 = '99991231'
					LEFT OUTER JOIN SY_SYSUSER I (NOLOCK) ON A.사원코드 = I.NO_EMP and I.YN_ONE ='T'
					left outer join 사원_사용인코드 s1(nolock) on A.사원코드 = s1.사원코드 and s1.보험사코드 ='ISR112'
					          and s1.해촉일자 = ( select max(해촉일자) from 사원_사용인코드 where 사원코드 = s1.사원코드 and 보험사코드 ='ISR112' )   --'99991231'  
					LEFT OUTER JOIN SY_HRCODE hr ON A.재직상세 =hr.CD_CODE and hr.CL_CODE = 'HU212'
					left outer join (
					   select 사원코드, '대상' 분급대상, 시작년월, 종료년월 from 사원_분급이력 g1
					       where 종료년월 = (select max(종료년월) from 사원_분급이력 where 사원코드 = g1.사원코드 )
					) B1 on A.사원코드 = B1.사원코드 
				WHERE A.사원코드 like isnull(@사원코드,'') +'%'
				  and A.사원명 like isnull(@사원명,'')+'%'
				  and A.직책코드 like isnull(@직책코드,'')+'%'
				  and A.권한코드 like isnull(@권한코드,'')+'%'
				  and A.재직구분 like isnull(@재직구분,'')+'%'
				  and DT.점포코드 IS NOT NULL
				  and A.사원코드 not in ('ADMIN')
				--ORDER BY DT.순서3, A.사원명
			  
			-- select * from #tmp_사원리스트
	

	if (@위해촉일='위촉일자')
	     insert into #tmp_결과
	     select * from #tmp_사원리스트 where 위촉일자 between @시작일자 and @종료일자
	else
	      insert into #tmp_결과
	     select * from #tmp_사원리스트 where 해촉일자 between @시작일자 and @종료일자	
		  
			 select * from #tmp_결과 order by 순서3,사원명
			  
		 
END


-- select 이메일,* from 사원마스터v 
--  select * from 사원_계좌정보

					  