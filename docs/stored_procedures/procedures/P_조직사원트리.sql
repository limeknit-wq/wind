 
-- P_조직사원트리  '0000000855','T'
CREATE proc [dbo].[P_조직사원트리]
  @점포코드  varchar(10) = '',
  @퇴직자포함여부  varchar(1)=''
  as
  set nocount on 

 begin

 if (@퇴직자포함여부 = 'T')
    select lvl,점포코드,점포명,사원코드,사원명,퇴직색상,회사코드,사업단,본부,지점,센터,팀
		  from ( -- 조직트리
				 select lvl,점포코드,점포명,'' 사원코드,'' 사원명 ,'' 직책코드,--'' NM_CODE,
						 회사코드,사업단,본부,지점,센터,팀, 순서3,  case when 사용여부 ='F' then 'red' else '' end 퇴직색상
				 from F_ORG_TopDown(@점포코드)
				 where 회사코드 IS NOT NULL

				 UNION ALL
				 -- 사원리스트.
				 select lvl+1,a.점포코드,
						
						b.사원명+' ['+b.직책+' ('+b.재직구분명+')]'
						
						,b.사원코드,b.사원명
						,b.직급코드_new 직책코드 -- 20231115 직급 정렬 요청
						-- ,b.직책코드_new 직책코드 -- 20231115 직급 정렬 요청으로 인해 주석 처리
						-- ,b.NM_JOBRES,
						,a.회사코드,a.사업단,a.본부,a.지점,a.센터,a.팀, 순서3,
						case when 퇴직여부='F' then '' else 'red' end 퇴직색상
				   from F_ORG_TopDown(@점포코드) a 
				   inner join 사원마스터V b (nolock) on  a.점포코드 =  b.직상점포코드  --and a.회사코드 IS NOT NULL
					                                        and b.사원코드 not in ('130001','130002','ADMIN')
															-- and b.퇴직여부 = 'F' 
				 ) TBL
		 --order by  순서3,회사코드,사업단,본부,지점,센터,팀 ,점포코드,lvl,직책코드,사원코드,사원명 asc
		  order by  순서3, 퇴직색상, 직책코드, 사원명 
 else begin
		 select lvl,점포코드,점포명,사원코드,사원명, '' 퇴직색상 ,회사코드,사업단,본부,지점,센터,팀,순서3
		  from ( -- 조직트리
				 select lvl,점포코드,점포명,'' 사원코드,'' 사원명 ,'' 직책코드,--'' NM_CODE,
						 회사코드,사업단,본부,지점,센터,팀,  순서3, '' 퇴직색상
				 from F_ORG_TopDown_현시점(@점포코드)
				 where 회사코드 IS NOT NULL
				  -- and 점포코드 <> '0000000000'
				 UNION ALL
				 -- 사원리스트.
				 select lvl+1,a.점포코드,

				         b.사원명+' ['+isnull(b.직책,'   ')+']'
						-- b.사원명+' ['+b.사원코드+' '+b.직책+' '+case when 퇴직여부='F' then '재직' else '퇴직' end+']'

						,b.사원코드,b.사원명
						,b.직급코드_new 직책코드 -- 20231115 직급 정렬 요청
						-- ,b.직책코드_new 직책코드 -- 20231115 직급 정렬 요청으로 인해 주석 처리
						-- ,b.NM_JOBRES
						,a.회사코드,a.사업단,a.본부,a.지점,a.센터,a.팀,순서3, '' 퇴직색상
				   from F_ORG_TopDown_현시점(@점포코드) a
				       inner join 사원마스터V b (nolock) on  a.점포코드 =  b.직상점포코드  --and a.회사코드 IS NOT NULL
					                                        and b.사원코드 not in ('130001','130002','ADMIN')
															and b.퇴직여부 = 'F' 
				 
					-- and a.점포코드 <> '0000000000'
				 ) TBL
		  --order by  순서3,회사코드,사업단,본부,지점,센터,팀, 점포코드,lvl,직책코드,사원명 asc
		  order by  순서3, 직책코드, 사원명 
 end
end


   --select 재직구분, 재직구분명, 퇴직여부,직책코드_new,직책명_new, 직책코드, 직급명_new,조직권한레벨,* from 사원마스터v 
 
