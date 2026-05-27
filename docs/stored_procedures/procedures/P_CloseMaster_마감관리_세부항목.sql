/*-- 마감작업
 통합마감관리
 IC,Kim
 2022.02.03
*/

-- select * from SY_마감_상세항목

-- exec P_CloseMaster_마감관리_세부항목 's','',2,'202202', '','',''
--  exec P_CloseMaster_마감관리_세부항목 'i',3,1,'202201','03','','admin'

CREATE proc [dbo].[P_CloseMaster_마감관리_세부항목]
@구분                varchar(1)='', -- s:조회, i:등록,수정, m: 마감해지관련.
@항목아이디          int = 0,
@마감아이디          int = 0, 
@업적년월			 varchar(6)='',
@마감항목            varchar(10) = '', 
@비고				 varchar(200)='',  
@등록사원			 varchar(10)='' ,
@해지구분            varchar(1) = ''  -- Z: 마감해지, Y:마감처리 로 상태만 변경.
as
 set nocount on;

 declare @pre_마감여부 varchar(1) ,
         @MSG varchar(100),
		 @마감구분 varchar(1)



 if @구분 = 's' 
  begin
   
    select a.* 
	         , NM_CODE as 마감항목명
			 , b2.사원명 as 마감해제사원명
			 , CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.마감해제일자)), 120) as 마감해제일 
	         , CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.등록일자)), 120) as 등록일
	         , CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.수정일자)), 120) as 수정일
			 , b.사원명 as 수정자
			-- , case when 마감항목 = '01' and 마감여부 ='Z' then '마감(재)처리' 
			----------------------------------------------------------------------
			, case when a.마감항목 = '01' then   -- 인사조직마감시...
			       case when c.마감여부 = 'Z' then
				        case when a.마감여부 = 'Y' then '마감완료'
					    else '마감(재)처리'
					    end
				  else -- c.마감여부 N, Y
				        case when a.마감여부 = 'Y' then '마감완료'
						else '마감처리'
						end   
			  end			       
			  else  -- 03 :  -- 지급대상확정에서, 마감해제인지 확인
			      case when a.마감여부 = 'Y' then '마감완료'
				  else 
				    case when c2.마감여부 ='Y' then '마감처리'  -- c2 : 인사마감
					else 
					     case when a.마감여부 ='Z' then '마감해제'
						 else '마감완료'
						 end
					end 
				  end
			  end as 마감처리
			 ----------------------------------------------------------------

			 , case when a.마감항목 = '01' then   -- 인사조직마감시...
			       case when c.마감여부 = 'Z' then
				        case when a.마감여부 = 'Y' then 'text'
					    else 'button'
					    end
				  else -- c.마감여부 N, Y
				        case when a.마감여부 = 'Y' then 'text'
						else 'button'
						end   
			  end			       
			  else  -- 03 :  -- 지급대상확정에서, 마감해제인지 확인
			      case when a.마감여부 = 'Y' then 'text'
				  else 
				    case when c2.마감여부 ='Y' then 'button'  -- c2 : 인사마감
					else 'text'
					end 
				  end
			  end as 마감여부버튼

             -----------------------------------------------------------
			,  case when a.마감항목 = '01' then   -- 인사조직마감시...
			       ( case when c.마감여부 = 'Z' then 'button' 
				          when a.마감여부 = 'Y' then 'text'
					 else 'button'  
					 end)   -- 지급대상확정에서, 마감해제인지 확인
			  else 
			      ( case when a.마감여부 = 'Z' then 'text' 
				         when a.마감여부 = 'Y' then 'text'
					     else 'button' 
				    end )
			  end as 마감여부버튼22 
			  ----------------------------------------------------------------
			,  case when a.마감항목 = '01' then   -- 인사조직마감시...
			      case when a.마감여부 = 'Y' then 
				     case when c.마감여부 in ('N','Z') then 'button' 
				          when a.마감여부 = 'Y' then 'text'
					 else 'button'  
					 end 
				  else
			        'text'
				  end  -- 지급대상확정에서, 마감해제인지 확인
			  else 
			      ( case when a.마감여부 = 'Z' then 'text' 
				         when a.마감여부 = 'N' then 'text'
					     else 'button' 
				    end )
			  end as 마감해제버튼  
             ------------------------------------------------------------------
			, case when a.마감항목 = '03' then   -- 지급대상확정에서 마감해제처리시...... 
			       ( case when a.마감여부 = 'N' then ''
				          when a.마감여부 = 'Y' then '해제'
						  when a.마감여부 = 'Z' then ''
					      else '' 
					end )
			   else 
			    -- 인사조직 마감시....
			    case when a.마감여부 = 'Y' then  
				--else  -- 'Y'
				     case when c.마감여부 in ('N','Z') then '해제'			
					 else ''
					 end 
				else ''
			    end  
			  end as 마감해제   
			  -----------------------------------------------------------------------            
			  ,  CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.인터이관일자)), 120)  as 이관일자  
			      
	 from SY_마감_상세항목 a(nolock)
	  inner join SY_HRCODE hr(nolock) on a.마감항목 = hr.CD_CODE and hr.CL_CODE = 'SY64' and hr.YN_USE ='T'
	  left outer join 사원마스터 b(nolock) on a.수정사원코드 = b.사원코드
	  left outer join 사원마스터 b2(nolock) on a.마감해제사원 = b2.사원코드
	  left outer join SY_마감_상세항목 c(nolock) on a.마감아이디 = c.마감아이디 and c.마감항목 = '03'
	  left outer join SY_마감_상세항목 c2(nolock) on a.마감아이디 = c2.마감아이디 and c2.마감항목 = '01'
	 where a.마감아이디 = @마감아이디 
	 order by a.마감항목   

  end

 if @구분 = 'd'   -- 삭제.

    delete from SY_마감_상세항목  where 항목아이디 = @항목아이디 and 업적년월 = @업적년월 and 마감항목 = @마감항목

 if (@구분 = 'm') 
 begin
      if (@해지구분 in ('Z','N')) -- Z: 마감해지, Y:마감처리 로 상태만 변경.
	  begin
	    
	     update a set 
		        마감여부 = @해지구분 ,
				마감해제사원 = @등록사원 ,
				마감해제일자 = getdate()
		  from  SY_마감_상세항목 a
		  where 항목아이디 = @항목아이디 
		    and 마감항목   = @마감항목  -- '03'  -- 지급대상확정에서만 사용...

	  end
 end

 
 if (@구분 = 'k')  -- 인터페이스 이관...
 begin
      if not exists( select 'x' from SY_마감_상세항목(nolock)
	        where 항목아이디 = @항목아이디 
			  and 업적년월 = @업적년월 
			  and 마감항목 = @마감항목 
			  and 마감여부 ='Y' ) 
			  begin
				   -- 인사마감이 진행된후 가능
				     SET @MSG = ' 해당 마감을 확정하신 이후에 인터페이스 이관이 가능합니다.';
				     RAISERROR(@MSG,16,-1)             
				     RETURN; 
				end
	  else		 
	  begin
	    
		exec mega_ifc..P_인사마감_에이전시프로이관 @업적년월,'01'  -- 마감항목  01:조직정보 
		exec mega_ifc..P_인사마감_에이전시프로이관 @업적년월,'02'  -- 마감항목  02:인사정보 
		exec mega_ifc..P_인사마감_에이전시프로이관 @업적년월,'03'  -- 마감항목  03:사용인코드

	     update a set
				인터이관일자 = getdate()
		  from  SY_마감_상세항목 a
		  where 항목아이디 = @항목아이디 
		    and 마감항목   = @마감항목   

	  end
 end

 if @구분 = 'i' begin  -- 마감처리, 재처리, 해지처리..
      
	  -- 기존있어서, 재마감항목이면,,
      if exists(select 1 from SY_마감_상세항목(nolock) where 항목아이디 = @항목아이디 and 마감아이디 = @마감아이디 )--and 마감아이디 = @마감아이디 and 업적년월 = @업적년월 and 마감항목 = @마감항목 )  
	  begin
	     
		 -- 마감처리여부...확인
		 select @pre_마감여부 = 마감여부 
		   from SY_마감_상세항목 (nolock)
		  where 항목아이디 = @항목아이디
		    and 마감아이디 = @마감아이디 
		    and 마감항목 = @마감항목 

		  -- 1. 마감전이면...
		  --if ( @pre_마감여부 ='N' ) 
		 -- begin
		     
			select @마감구분 = STR_RELATION1 from SY_HRCODE hr(nolock) 
			  where hr.CL_CODE = 'SY64' 
			   and  hr.CD_CODE = @마감항목
			   and hr.YN_USE ='T'

			/* select @마감구분 = (
				 case @마감항목 when '01' then 'O'  -- 조직마감
								when '02' then 'I'  -- 인사마감
								when '03' then 'A'  -- 지급대상자 마감
				 end )
             */
			 if @마감항목 = '03' begin  -- 지금대상자마감이면, 현재월로 변경
			    
				if not exists(select 'x' from SY_마감_상세항목 where  마감아이디 = @마감아이디 and 업적년월 = @업적년월 and 마감항목 = '01' and 마감여부='Y') -- 인사마감이 이뤄지지 않았다면...안됨..
				begin
				   -- 인사마감이 진행된후 가능
				     SET @MSG = '[인사마감 미처리] 지급대상자 확정은 인사마감이 진행된 이후에 가능합니다.';
				     RAISERROR(@MSG,16,-1)             
				     RETURN; 
				end

	            set @업적년월 =  convert(varchar(6), dateadd(m,+1,@업적년월+'01'),112)
			 end  

			 
			 -- 항목별 마감처리.	            
		     exec P_CloseMaster_마감생성 @마감구분,'Y',@업적년월,@등록사원 
			 
			  update a  -- 상태업데이트.
			   set		       
				   마감여부     = 'Y' 
				  ,비고         = @비고
				  ,수정사원코드 = @등록사원
				  ,수정일자     = getdate()
			 from SY_마감_상세항목 a
			 where 항목아이디 = @항목아이디 
			   and 마감아이디 = @마감아이디  
			   and 마감항목 = @마감항목 

			   insert into 마감마스터_변경이력(마감아이디,업적년월, 비고,등록사원코드)
			   select @마감아이디, @업적년월, @마감항목,@등록사원
			   
		 -- end 
      end

	end

	 /* else  -- 신규등록...
	    if not exists(select 'x' from SY_마감_관리마스터 where 업적년월 = @업적년월 ) 
		begin
	      insert into SY_마감_관리마스터( 업적년월, 인사마감,조직마감,  비고,등록사원코드)		
		  select @업적년월, @인사마감, @조직마감, @비고,@등록사원
        end
		*/
 
  