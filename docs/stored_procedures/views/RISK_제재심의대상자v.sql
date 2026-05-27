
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