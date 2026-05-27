
/*
  -- 증명서 승인처리 결재라인과 승인내역 조회
  -- 공용코드 : SY34, SY35 를 이용함.


  @P0 nvarchar(4000),@P1 nvarchar(4000)',N'EXEC dbo.P_CertificateIssuePgm_승인처리 
	 @P0
	, @P1
                ',N'212988',N'16524'

  -- exec P_CertificateIssuePgm_승인처리 'A02','201018'
*/
CREATE proc [dbo].[P_CertificateIssuePgm_승인처리]
@발급구분          nvarchar(3) = '',  -- A01 : 증명서, A02 : 입사신청서, A03: 퇴사신청서
@발급대상사번      nvarchar(10) = '',
@일련번호		   nvarchar(10) = '',
@실결재자          nvarchar(10) = ''
as
  set nocount on

   
-- 1. 발급대상자의 결재라인 찾기..
select * into #tmp from (    --  drop table #tmp
select d.NM_CODE as 결재라인명, b.결재라인, b.결재사원코드 as 원결재자코드,c.사원명 as 원결재자명,c.직책 as 원결재자직책,c.지점명 as 원결재자지점명 
  from 사원마스터 a ,  
       사원_증명서결재라인 b , 
	   사원마스터v c ,
	   SY_HRCODE d
where a.사원코드 =   @발급대상사번
  and (b.점포코드 = a.지사  or b.점포코드 = a.지점 or b.점포코드 = a.팀)
  and convert(varchar(8),getdate(),112) between 시작일자 and 종료일자
  and b.결재구분 = '01'
  and b.결재사원코드 = c.사원코드 
  and d.CL_CODE = 'sy34' 
  and d.CD_CODE <> '*'
  and d.YN_USE ='T'
  and d.cd_code = b.결재라인    
union
 select '본사승인','04','','','','본사' 
 --  from 사원마스터v
 --  where 사원코드 = @본사사원코드 
/*
select '01',사원코드,사원명,직책,소속조직명 from 사원마스터v where 사원코드 = 'ADMIN'   -- 본사사람... 
 */
 ) dd
 order by 결재라인 
  
  create table #tmp_승인(
   발급대상사번        nvarchar(10) null,
   발급일련번호        bigint,
   결재일자            nvarchar(8) null,
   결재상태            nvarchar(10) null,
   결재상태값          nvarchar(20) null,
   점포구분_HR         nvarchar(20) null,
   실결재자사원코드    nvarchar(10) null,
   실결재자명          nvarchar(50) null,
   실결재자직책        nvarchar(50) null,
   실결재자지점명      nvarchar(100) null
  )

  -- 2. 발급일련번호의 해당 승인리스트....찾기 
  if @발급구분 ='A01'  -- 증명서

		  insert into #tmp_승인
		  select a.발급대상사번,b.발급일련번호,b.결재일자,b.결재상태,(select nm_code from SY_HRCODE where CL_CODE = 'sy35' and CD_CODE <> '*' and YN_USE ='T' and cd_code = b.결재상태) 결재상태값,
				 (select CD_CODE from SY_HRCODE where CL_CODE = 'sy35' and CD_CODE <> '*' and YN_USE ='T' and cd_code = b.결재상태) 점포구분_HR,
				 b.실결재사원코드, 
				 c.사원명 실결재자명, 
				 isnull(dbo.UFN_GET_NMCODE('IS10', b.실결재자직책),'') as 실결재자직책, 
				 c.지점명 as 실결재자지점명  
		   from 사원_증명서발급신청 a
				left outer join 사원_증명서발급승인 b on a.일련번호 = b.발급일련번호,
				사원마스터v c 
		 where a.일련번호=@일련번호 
		   and b.실결재사원코드 = c.사원코드 
    

  if @발급구분 ='A02'  -- 입사신청서

           insert into #tmp_승인
		   select a.입사자발급사원번호,b.발급일련번호,b.결재일자,b.결재상태,(select nm_code from SY_HRCODE where CL_CODE = 'sy35' and CD_CODE <> '*' and YN_USE ='T' and cd_code = b.결재상태) 결재상태값,
				 (select CD_CODE from SY_HRCODE where CL_CODE = 'sy35' and CD_CODE <> '*' and YN_USE ='T' and cd_code = b.결재상태) 점포구분_HR,
				 b.실결재사원코드, 
				 c.사원명 실결재자명, 
				 isnull(dbo.UFN_GET_NMCODE('IS10', b.실결재자직책),'') as 실결재자직책, 
				 c.지점명 as 실결재자지점명 
		   from 사원_입사신청서요청 a
				left outer join 사원_증명서발급승인 b on a.일련번호 = b.발급일련번호,
				사원마스터v c 
		 where a.일련번호=@일련번호 
		   and b.실결재사원코드 = c.사원코드 

  if @발급구분 ='A03' -- 퇴사신청서
           insert into #tmp_승인
		   select a.입사자발급사원번호,b.발급일련번호,b.결재일자,b.결재상태,(select nm_code from SY_HRCODE where CL_CODE = 'sy35' and CD_CODE <> '*' and YN_USE ='T' and cd_code = b.결재상태) 결재상태값,
				 (select CD_CODE from SY_HRCODE where CL_CODE = 'sy35' and CD_CODE <> '*' and YN_USE ='T' and cd_code = b.결재상태) 점포구분_HR,
				 b.실결재사원코드, 
				 c.사원명 실결재자명, 
				 isnull(dbo.UFN_GET_NMCODE('IS10', b.실결재자직책),'') as 실결재자직책, 
				 c.지점명 as 실결재자지점명 
		   from 사원_입사신청서요청 a
				left outer join 사원_증명서발급승인 b on a.일련번호 = b.발급일련번호,
				사원마스터v c 
		 where a.일련번호=@일련번호 
		   and b.실결재사원코드 = c.사원코드 



  select * from #tmp a
    left outer join #tmp_승인 b on a.결재라인 = b.점포구분_HR
  order by a.결재라인 

