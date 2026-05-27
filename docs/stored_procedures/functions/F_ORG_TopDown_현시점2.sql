-- Type: SQL_TABLE_VALUED_FUNCTION



/************************************************************
 DESC :  현재시점에서...   
	     점포코드로 하위조직 구조 구하는 함수
		 - 현시점의 사용여부 = 'T' 로 살아있는 조직구조만.

select * from F_ORG_TopDown_현시점('0000000001')  order by 순서3   --no_level
 ************************************************************/
  
  -- drop function F_ORG_TopDown_현시점

 create FUNCTION [dbo].[F_ORG_TopDown_현시점2]
( 
  --@OG_LEVEL   int,        -- 조직레벨,
  @점포코드    varchar(10) = '' 
)

RETURNS @ORG Table
(
  lvl              int,  
  점포코드         varchar(50),  --해당 조직코드값
  직상점포코드     varchar(50),  --해당 조직의 상위조직코드값
  시작일           varchar(8), 
  종료일           varchar(8), 
  점포명           varchar(50), 
  조직구분코드     varchar(50),   -- 조직구분코드
  조직구분명       varchar(50),   -- 조직구분명
  레벨             int,           -- 레벨구분
  사용여부         varchar(50), 
  폐쇄일자         varchar(8),    -- 폐쇄일자
  변경일자         varchar(8),    -- 변경일자
  순서1             BIGINT,           -- 순서...
  순서2            varchar(20),--bigINT,        -- DISPLAY 순서, 로직에서 만드는거..
  순서3            numeric(18,0),
  순서4            numeric(18,0),
  --CD_DEPTALL       varchar(200),  --조직 전체코드값
  회사코드         varchar(50),  --조직코드레벨(00)
  채널             varchar(50),  --조직코드레벨(01)
  본부             varchar(50),  --조직코드레벨(02)
  사업단           varchar(50),  --조직코드레벨(03)
  지사             varchar(50),  --조직코드레벨(04)
  지점             varchar(50),  --조직코드레벨(05)
  팀               varchar(50),  --조직코드레벨(06)

  본부명			varchar(50),	--조직코드레벨(02)
  사업단명			varchar(50),	--조직코드레벨(03)
  지사명			varchar(50),	--조직코드레벨(04)
  지점명			varchar(50),	--조직코드레벨(05)
  팀명				varchar(50),	--조직코드레벨(06)

  점포코드01       varchar(50),  --조직코드레벨(07)
  점포코드02       varchar(50),  --조직코드레벨(08)
  점포코드03       varchar(50),  --조직코드레벨(09)
  점포코드04       varchar(50),   --조직코드레벨(10)
  직상점포명       varchar(50),    -- 직상위조직명.
  과거조직코드     varchar(10), 
  협회지점번호	   varchar(10),		--추가
  협회등록지점장명 varchar(50),		--추가

  점포유형			varchar(10),		--추가
  도입점포코드		varchar(10),
  실적포함여부      varchar(1), -- 추가, T:포함, F:미포함
  지사버전정산대상  varchar(1),

  점포명_단축		varchar(50),
  점포영업유무     varchar(1),
  직할여부			varchar(1),
  단축본부명		varchar(50),
  분담금대상여부    varchar(1),
  정산방식          varchar(10)
)
AS
BEGIN
--WITH   
 

   declare @lvl as int
   select @lvl = 0 -- @OG_LEVEL

  -- CREATE CLUSTERED INDEX [@ORG_1] ON @ORG ( 점포코드)

   -- 0.기준 조직 저장 : 조직코드에 따라 하위가 보여지게... 기본회사 : 0000000001 
   insert into @ORG(lvl, 점포코드, 직상점포코드, 시작일, 종료일, 점포명, 조직구분코드, 조직구분명, 레벨, 사용여부, 폐쇄일자, 변경일자, 순서1,순서2,순서3,순서4,
                    회사코드,채널,본부,사업단,지사,지점,팀,
					본부명,지사명,지점명,팀명,
					점포코드01,점포코드02,점포코드03,점포코드04 ,직상점포명 ,과거조직코드,협회지점번호,협회등록지점장명,
					실적포함여부,지사버전정산대상,점포명_단축,점포영업유무, 점포유형,도입점포코드, 직할여부, 단축본부명, 분담금대상여부,정산방식)
   select @lvl,점포코드, 직상점포코드, a.시작년월, a.종료년월, 점포명, 점포분류, '', 점포레벨, 사용여부, '', '',a.순서1,a.순서2,순서3,순서4,
          회사코드,채널,본부,사업단,지사,지점,팀,
		  본부명,지사명,지점명,팀명,
		  점포코드01,점포코드02,점포코드03,점포코드04,a.직상점포명,a.과거조직코드,a.협회지점번호,a.협회등록지점장명,
		  a.실적포함여부,a.지사버전정산대상,점포명_단축,a.점포영업유무,점포유형,도입점포코드, 직할여부, a.단축본부명, a.분담금대상여부,a.정산방식
     from 점포마스터_시점별V AS a (nolock) 
    where 점포코드 = @점포코드 
	  and convert(varchar(6),getdate(),112) between a.시작년월 and a.종료년월
	  and 사용여부 = 'T'  -- 살아있는 조직..


   While (@@ROWCOUNT > 0) 
   begin
       set @lvl = @lvl + 1 

       insert into @ORG(lvl, 점포코드, 직상점포코드, 시작일, 종료일, 점포명, 조직구분코드, 조직구분명, 레벨, 사용여부, 폐쇄일자, 변경일자, 순서1,순서2,순서3,순서4,
                    회사코드,채널,본부,사업단,지사,지점,팀,
					본부명,지사명,지점명,팀명,
					점포코드01,점포코드02,점포코드03,점포코드04 ,직상점포명 ,과거조직코드,협회지점번호,협회등록지점장명,
					실적포함여부,지사버전정산대상,점포명_단축,점포영업유무,점포유형,도입점포코드, 직할여부, 단축본부명, 분담금대상여부,정산방식)
	   SELECT @lvl, a.점포코드, a.직상점포코드, a.시작년월, a.종료년월, a.점포명, 점포분류, '', a.점포레벨, a.사용여부, '', ''
	          ,a.순서1,a.순서2,a.순서3,a.순서4,
			  a.회사코드,a.채널,a.본부,a.사업단,a.지사,a.지점,a.팀,
			  a.본부명,a.지사명,a.지점명,a.팀명,
			  a.점포코드01,a.점포코드02,a.점포코드03,a.점포코드04,a.직상점포명,a.과거조직코드,a.협회지점번호,a.협회등록지점장명,
			  a.실적포함여부,a.지사버전정산대상,a.점포명_단축,a.점포영업유무,a.점포유형,a.도입점포코드, A.직할여부, a.단축본부명,a.분담금대상여부,a.정산방식
	     from 점포마스터_시점별V a (nolock), @ORG  AS b  
        where b.lvl = @lvl-1   
		  and a.사용여부 = 'T'
		  and a.직상점포코드 = b.점포코드
		  and convert(varchar(6),getdate(),112) between a.시작년월 and a.종료년월
		       
   end 
       

	-- Return the result of the function
	RETURN 

END
/*
select * from OG_DEPT_MST where cd_dept ='0000000639'
select * from OG_DEPT_MST where cd_dept ='0000000100'
select * from OG_DEPT_MST where cd_dept ='0000000015'
*/



 

  

