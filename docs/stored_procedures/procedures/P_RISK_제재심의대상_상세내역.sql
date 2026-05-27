-- =============================================
-- Author:		강지영
-- Create date: 2022.03.09
-- Description:	제재심의대상 상세내역 (팝업)

-- EXEC SP_TABLESPEC 'RISK_제재심의대상자v'
-- EXEC SP_TABLESPEC 'RISK_제재심의위일정'
-- EXEC SP_TABLESPEC 'RISK_제재심의대상자'

--   P_RISK_제재심의대상_상세내역 5
-- =============================================
CREATE proc [dbo].[P_RISK_제재심의대상_상세내역]
   @대상자일련번호   int = 0

as

  -- 1. 신계약 최근(6개월)
  -- 2.재정보증합계
  -- 3.RMS등급
  -- 4.관심계약(최근 6개월)
  -- 5.인사유의자(최근 6개월)
  -- 6.민원리스트
  -- 7.유지율
  -- 7.고액유지율 
 
  set nocount on;

  declare @기준년월  varchar(6)
         ,@사원코드  varchar(10)
		 ,@신계약건수 int
		 ,@신계약금액 numeric(18,0)

 select @기준년월 = a.기준년월, @사원코드 = a.사원코드     
  from RISK_제재심의대상자v a	
  where a.대상자일련번호 = 5


  create table #tmp_결과(

   대상자일련번호				int,
   심의위일련번호				int,
   해당년월                       varchar(6),
   사업단                         varchar(80),
   본부                           varchar(80),
   지점                           varchar(80),
   사원코드                       varchar(10),
   사원명                         varchar(20),
   위촉일                         varchar(8),
   해촉일                         varchar(8),
   재직구분                       varchar(50),
   선정사유                       varchar(50),
   선정상세사유                   varchar(50),
   해당제재명                     varchar(50),
   소명서                         varchar(100),
   지점의견                       varchar(100),
   사업단의견                     varchar(200),
   신계약_건수                    int default 0,
   신계약_보험료                  numeric(18,0) default 0,
   재정보증합계                   numeric(18,0) default 0,
   RMS등급                        varchar(50),
   관심계약                       varchar(10),
   인사유의자                     varchar(10),
   유효제재이력_회차              varchar(10),
   유효제재이력_선정사유          varchar(80),
   유효제재이력_제재심의결과      varchar(80),

   접수일                         varchar(8),
   종결일						  varchar(8),
   민원구분						  varchar(50),
   민원유형_대분류				  varchar(50),
   민원유형_소분류				  varchar(50),
   접수처명						  varchar(50),
   증권번호						  varchar(50),
   보종							  varchar(50),
   보험료                         numeric(18,0) default 0,
   회차                           int default 0,

   유지율_4                       numeric(5,2) default 0,
   유지율_7                       numeric(5,2) default 0,
   유지율_13					  numeric(5,2) default 0,
   유지율_25					  numeric(5,2) default 0,
   고액유지율_4					  numeric(5,2) default 0,
   고액유지율_7					  numeric(5,2) default 0,
   고액유지율_13				  numeric(5,2) default 0,
   고액유지율_25				  numeric(5,2) default 0,

   제재심의_결과제재명            varchar(50),
   제재심의_상세제재내용		  varchar(80),
   제재심의_결과통지서			  varchar(50),
   제재심의_과태료부과			  varchar(50),
   제재심의_부과여부			  varchar(2),
   제재심의_부과액				  numeric(18,0) default 0,
   제재심의_사고명				  varchar(80),
   제재심의_사고기간			  varchar(20),
   제재심의_제재사항			  varchar(80),
   제재심의_제재일				  varchar(8),
   제재심의_비고				  varchar(80)


  )
   -- 1. 신계약 최근(6개월)
   select @신계약건수 = count(*)
        , @신계약금액 = isnull(sum(초회보험료),0)
     from 계약마스터 (nolock) 
     where 모집사원코드 =  @사원코드 
	   and 계약일자 between  convert(varchar(6), dateadd(m,-6, @기준년월+'01'),112)+'01' and @기준년월+'31'
	  -- and 계약상태 = 'C01'  -- 정상


  insert into #tmp_결과 ( 해당년월,사업단, 본부, 지점, 사원코드, 사원명, 위촉일, 해촉일, 재직구분, 선정사유
  ,지점의견, 사업단의견,소명서, 해당제재명,신계약_건수,신계약_보험료,대상자일련번호, 심의위일련번호 )
   
 select 기준년월,사업단명, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 해촉일자, 재직구분명 , 선정사유명
 ,지점의견, 사업단의견,소명서파일명, 해당제재명 , @신계약건수, @신계약금액,대상자일련번호, 심의위일련번호   
  from RISK_제재심의대상자v a	
  where a.대상자일련번호 = @대상자일련번호
  

   select * from #tmp_결과



  ----- view 를 미리만들어 놓을것.. 
/*
  create view RISK_제재심의대상자v 
  as
  select  b.기준년월, hu.사원코드, hu.사원명, hu.사업단명, hu.본부명, hu.지점명, hu.위촉일자, hu.해촉일자, hu.재직구분명 
         , hr1.NM_CODE as 진행상태명
		 , hr2.NM_CODE as 선정사유명
		 , hr3.NM_CODE as 해당제재명
		 , hr4.NM_CODE as 결과제재명칭 
		 , a.심의위일련번호
         , a.대상자일련번호
         , a.대상사원코드
         , a.진행상태
         , a.대상등록일
         , a.선정사유
         , a.해당제제명
         , a.과태료부과
         , a.유효제재이력
         , a.소명서파일명
         , a.소명서파일경로
         , a.결과제재명
         , a.수령확인
         , a.상벌사항등록
         , a.지점의견
         , a.사업단의견
         , a.비고
         , a.등록사원코드
    from RISK_제재심의대상자 a
	 inner join RISK_제재심의위일정 b(nolock) on a.심의위일련번호 = b.심의위일련번호
     inner join 사원마스터v hu(nolock) on a.대상사원코드 = hu.사원코드 
     left outer join SY_HRCODE hr1(nolock) on a.진행상태 = hr1.CD_CODE   and hr1.CL_CODE='RM401'  -- 진행상태명
	 left outer join SY_HRCODE hr2(nolock) on a.선정사유 = hr2.CD_CODE   and hr2.CL_CODE='RM402'  -- 선정사유
	 left outer join SY_HRCODE hr3(nolock) on a.해당제제명 = hr3.CD_CODE and hr3.CL_CODE='RM403'  -- 해당제제명
	 left outer join SY_HRCODE hr4(nolock) on a.결과제재명 = hr4.CD_CODE and hr4.CL_CODE='RM404'  -- 결과제재명 

*/
/*
	create table RISK_제재심의위일정(
 심의위일련번호   int identity(1,1) not null,
 기준년도         varchar(4) not null,
 심의회차         varchar(2) not null,
 심위개최일       varchar(8) null,
 기준년월         varchar(6) null,
 소명시작일       varchar(8) null,
 소명종료일       varchar(8) null,
 제재통보일       varchar(8) null,
 제재시행일       varchar(8) null,
 비고             varchar(100) null,

 등록사원코드     varchar(10) not null,
 등록일자         datetime default getdate(),
 수정사원코드     varchar(10) null,
 수정일자         datetime null,
 primary key(심의위일련번호)
 )

 create table RISK_제재심의대상자(
 심의위일련번호   int not null,
 대상자일련번호   int identity(1,1) not null,
 대상사원코드     varchar(10) not null,
 진행상태         varchar(2) null,  -- 공통코드 : RM401
 대상등록일       varchar(8) null,
 선정사유         varchar(2) null,   -- 공통코드 : RM402
 해당제제명       varchar(2) null,   -- 공통코드 : RM403
 과태료부과       varchar(1) null,   -- Y/N
 유효제재이력     varchar(1) null,   -- Y/N 
 소명서파일명     varchar(100) null,
 소명서파일경로   varchar(200) null,
 결과제재명       varchar(2) null,   -- 공통코드  : RM404
 -- 결과통지서       varchar(2) null,   -- 리포트로 출력...
 수령확인         datetime    null,  -- 결과통지서 다운 일자. 결과통지서 클릭시,,해당사원코드로
 상벌사항등록     varchar(1)  null,   -- Y/N
 지점의견         varchar(100) null,
 사업단의견       varchar(100) null,
 비고             varchar(100) null,

 등록사원코드     varchar(10) not null,
 등록일자         datetime default getdate(),
 수정사원코드     varchar(10) null,
 수정일자         datetime null,
 primary key(심의위일련번호)
 )
 */