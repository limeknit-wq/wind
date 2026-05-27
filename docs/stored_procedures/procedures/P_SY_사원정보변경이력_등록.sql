/*
   사원 인사정보 변경 이력 저장
   IC,kim
   2017.02.01
*/ 

CREATE proc [dbo].[P_SY_사원정보변경이력_등록] 
  @변경구분코드            AS NVARCHAR(10)
, @작업일자                as NVARCHAR(8)
, @주민번호                AS NVARCHAR(13)

, @변경전_사원코드         AS NVARCHAR(10)
, @변경전_사원명           AS NVARCHAR(30)

, @변경전_본부             AS NVARCHAR(10)
, @변경전_지사             AS NVARCHAR(10)
, @변경전_지점             AS NVARCHAR(10)
, @변경전_팀               AS NVARCHAR(10)
, @변경전_본부명           AS NVARCHAR(50)
, @변경전_지사명           AS NVARCHAR(50)
, @변경전_지점명           AS NVARCHAR(50)
, @변경전_팀명             AS NVARCHAR(50) 

, @변경전_직책코드         AS NVARCHAR(10)
, @변경전_권한그룹         AS NVARCHAR(10) 
, @변경후_사원코드         AS NVARCHAR(10)
, @변경후_사원명           AS NVARCHAR(30)

, @변경후_본부             AS NVARCHAR(10)
, @변경후_지사             AS NVARCHAR(10)
, @변경후_지점             AS NVARCHAR(10)
, @변경후_팀               AS NVARCHAR(10)

, @변경후_본부명           AS NVARCHAR(50)
, @변경후_지사명           AS NVARCHAR(50)
, @변경후_지점명           AS NVARCHAR(50)
, @변경후_팀명             AS NVARCHAR(50)

, @변경후_직책코드         AS NVARCHAR(10)
, @변경후_권한그룹         AS NVARCHAR(10)
, @비고                    AS NVARCHAR(80)

, @등록사원코드            AS NVARCHAR(10)

, @변경전_재직상세                as varchar(5) = ''
, @변경후_재직상세                as varchar(5) = ''
as 

   if isnull(@작업일자,'') = '' set @작업일자 = convert(varchar(8),getdate(),112)

 --  select * from SY_사원정보변경이력


 --사원변경 이력
  
     -- A:입사 , 
	 -- B:재입사     (IF @OLD_YN_RETIRE = 'T' AND @YN_RETIRE = 'F'), 
	 -- C:퇴사       : IF @OLD_YN_RETIRE = 'F' AND @YN_RETIRE = 'T'
	 -- D:팀이동     : IF @OLD_CD_TEAM <> @BR_TEAMCODE
	 -- E: 지사, 지점 ., 점포소속이동 IF @OLD_CD_BRANCH <> @CD_DEPT
	 -- F: 권한변경, IF @OLD_CD_AUTHORITY <> @CD_AUTHORITY
	 -- G: 직책변경,  IF @OLD_CD_JOBRES <> @CD_JOBRES

        INSERT INTO SY_사원정보변경이력
                (  주민번호                 -- NO_RES
                ,  변경구분코드             -- GB_HISTORY

                ,  변경전_사원코드          -- BF_NO_EMP
                ,  변경전_사원명            -- BF_NM_KORNAME

                ,  변경전_본부 
				,  변경전_지사              --  
                ,  변경전_지점              -- BF_CD_BRANCH
                ,  변경전_팀                -- BF_CD_TEAM
				,  변경전_본부명 
				,  변경전_지사명              --  
                ,  변경전_지점명              -- BF_CD_BRANCH
                ,  변경전_팀명                -- BF_CD_TEAM

                ,  변경전_직책코드          -- BF_CD_JOBRES
                ,  변경전_권한그룹          -- BF_CD_AUTORITY
                ,  변경전_재직상세          -- hu212

				,  변경일자_구분코드관련일  -- HISTORY_DATE

                ,  변경후_사원코드          -- AF_NO_EMP
                ,  변경후_사원명            -- AF_NM_KORNAME

				,  변경후_본부 
                ,  변경후_지사               --  
                ,  변경후_지점              -- AF_CD_BRANCH
                ,  변경후_팀                --  AF_CD_TEAM
				,  변경후_본부명 
                ,  변경후_지사명               --  
                ,  변경후_지점명              -- AF_CD_BRANCH
                ,  변경후_팀명                --  AF_CD_TEAM

                ,  변경후_직책코드          -- AF_CD_JOBRES
                ,  변경후_권한그룹          -- AF_CD_AUTORITY
				,  변경후_재직상세          -- hu212

                ,  비고                     -- ETC_MEMO

                ,  등록사원코드             -- NO_REGIST
                ,  등록일자                 -- DT_REGIST
                ,  수정사원코드             -- NO_MODIFY
                ,  수정일자                 -- DT_MODIFY
                )
        VALUES  (
		          @주민번호 
				, @변경구분코드

				, @변경전_사원코드
				, @변경전_사원명 

				, @변경전_본부 
				, @변경전_지사
				, @변경전_지점
				, @변경전_팀
				, @변경전_본부명 
				, @변경전_지사명
				, @변경전_지점명
				, @변경전_팀명

				, @변경전_직책코드
				, @변경전_권한그룹 
				, @변경전_재직상세

				, @작업일자                 -- B => 재입사일, C => 퇴사일, D:팀이동일

				, @변경후_사원코드
				, @변경후_사원명
				 
				, @변경후_본부 
				, @변경후_지사
				, @변경후_지점
				, @변경후_팀
				, @변경후_본부명 
				, @변경후_지사명
				, @변경후_지점명
				, @변경후_팀명

				, @변경후_직책코드
				, @변경후_권한그룹
				, @변경후_재직상세

				, @비고
				, @등록사원코드
				, getdate()
				, @등록사원코드
				, getdate()
             );
			  

        /****************************************************************************************/
      
