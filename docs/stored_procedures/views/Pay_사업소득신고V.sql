


 

CREATE view [dbo].[Pay_사업소득신고V] 
as
 select a.지급년월, convert(varchar(6),dateadd(m,2, dateadd(d,-day(지급년월+'01'),지급년월+'01')),112) as 귀속년월, 
        a.지급년월일 지급일자,
		a.내외국인 ,
        -- convert(varchar(8),dateadd(m,2, dateadd(d,-day(지급년월+'01'),지급년월+'01')),112) as 지급일자,
        a.사원코드,b.사원명,  소득액, 소득세, 지방소득세, (isnull(소득세,0)+isnull(지방소득세,0)) 세액계, 차인지급액, '3.0' 세율,
        b.주민번호, case when isnull(b.현주소1,'') = '' then 주민등록지주소1 else 현주소1 end 주소,
		b.본부명,b.본부,b.지사명,b.지사, b.지점명, b.지점,b.팀명,b.팀, b.직상점포코드 ,일련번호 

   from Pay_사업소득신고 a

    inner join 사원마스터v b on a.사원코드 = b.사원코드 





