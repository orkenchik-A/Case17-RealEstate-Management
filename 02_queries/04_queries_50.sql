-- Case 17: 50 PostgreSQL queries
-- Run after 01_schema.sql and 02_seed_data.sql.
-- Q35-Q40 are data-management demonstrations; run on a disposable copy or review first.


-- Q01: Соңғы енгізілген 20 объектіні шығару.
SELECT * FROM properties ORDER BY created_at DESC LIMIT 20;


-- Q02: Қайталанбайтын қалалар тізімі.
SELECT DISTINCT city FROM property_addresses ORDER BY city;


-- Q03: Бағасы 20–80 млн KZT аралығындағы хабарландырулар.
SELECT listing_id, asking_price FROM listings WHERE asking_price BETWEEN 20000000 AND 80000000 ORDER BY asking_price;


-- Q04: Белсенді сату және жалға беру ұсыныстары.
SELECT * FROM listings WHERE listing_type IN ('SALE','RENT') AND listing_status='ACTIVE';


-- Q05: Жөндеуді қажет етпейтін, кемінде 2 бөлмелі объектілер.
SELECT * FROM properties WHERE condition_status <> 'NEEDS_REPAIR' AND bedrooms >= 2;


-- Q06: Орталық аудандағы объектілер.
SELECT * FROM property_addresses WHERE district LIKE '%Central%';


-- Q07: Бюджет шарттарының біріне сай сатып алушылар.
SELECT * FROM buyers WHERE budget_max > 70000000 OR budget_min < 10000000;


-- Q08: Кері шарт арқылы алынған белсенді емес емес хабарландырулар.
SELECT * FROM listings WHERE NOT listing_status='WITHDRAWN' ORDER BY listed_on DESC LIMIT 30;


-- Q09: Объектілердің жалпы саны.
SELECT COUNT(*) AS property_count FROM properties;


-- Q10: Ауданның орташа, ең кіші және ең үлкен мәні.
SELECT AVG(area_sqm) AS average_area, MIN(area_sqm) AS min_area, MAX(area_sqm) AS max_area FROM properties;


-- Q11: Аяқталған мәмілелердің жалпы сомасы.
SELECT SUM(deal_amount) AS total_deal_value FROM deals WHERE deal_status='COMPLETED';


-- Q12: Төлемдерді мәртебесі бойынша агрегаттау.
SELECT payment_status, COUNT(*) AS payments_count, SUM(amount) AS amount_total FROM payments GROUP BY payment_status;


-- Q13: Сату/жалға беру бойынша орташа баға.
SELECT listing_type, ROUND(AVG(asking_price),2) AS avg_price FROM listings GROUP BY listing_type;


-- Q14: Кемінде 20 объектісі бар санаттар.
SELECT pt.type_name, COUNT(*) AS property_count FROM properties p JOIN property_types pt USING(property_type_id) GROUP BY pt.type_name HAVING COUNT(*) >= 20;


-- Q15: WHERE және HAVING бірге: белсенді ұсыныстары көп қалалар.
SELECT a.city, COUNT(*) AS listings_count FROM property_addresses a JOIN properties p USING(property_id) JOIN listings l USING(property_id) WHERE l.listing_status='ACTIVE' GROUP BY a.city HAVING COUNT(*) > 20;


-- Q16: Кемінде 5 мәміле жасаған агенттер.
SELECT agent_id, COUNT(*) AS deal_count FROM deals GROUP BY agent_id HAVING COUNT(*) >= 5 ORDER BY deal_count DESC;


-- Q17: Төлем тәсілдерін топтау және сүзу.
SELECT payment_method, COUNT(*) AS cnt, AVG(amount) AS avg_payment FROM payments GROUP BY payment_method HAVING COUNT(*) > 50;


-- Q18: Үш немесе одан көп объектісі бар сатушылар.
SELECT seller_id, COUNT(*) AS properties_count FROM properties GROUP BY seller_id HAVING COUNT(*) >= 3;


-- Q19: Жарияланым мәртебелері бойынша топтау.
SELECT listing_status, COUNT(*) AS cnt FROM listings GROUP BY listing_status HAVING COUNT(*) > 10;


-- Q20: INNER JOIN: хабарландыру және объект.
SELECT l.listing_id,p.title,l.asking_price FROM listings l INNER JOIN properties p ON p.property_id=l.property_id;


-- Q21: LEFT JOIN: мекенжайы бар/жоқ объектілер.
SELECT p.property_id,p.title,a.city,a.district FROM properties p LEFT JOIN property_addresses a USING(property_id);


-- Q22: RIGHT JOIN: мәмілелер және сатып алушы.
SELECT b.buyer_id,b.first_name,d.deal_id,d.deal_amount FROM buyers b RIGHT JOIN deals d USING(buyer_id);


-- Q23: FULL OUTER JOIN: агенттер мен мәмілелер.
SELECT a.agent_id,a.first_name,d.deal_id FROM agents a FULL OUTER JOIN deals d USING(agent_id);


-- Q24: Төрт кестені біріктіріп мәміле мәліметі.
SELECT d.deal_id,d.deal_amount,b.first_name AS buyer_name,a.first_name AS agent_name,br.branch_name FROM deals d JOIN buyers b USING(buyer_id) JOIN agents a USING(agent_id) JOIN branches br USING(branch_id);


-- Q25: Төрт кесте: объект, түрі, мекенжайы, ұсыныс.
SELECT l.listing_id,p.title,pt.type_name,pa.city,l.asking_price FROM listings l JOIN properties p USING(property_id) JOIN property_types pt USING(property_type_id) JOIN property_addresses pa USING(property_id);


-- Q26: Мәміле сомасы мен төлем жиынтығы.
SELECT d.deal_id,d.deal_date,d.deal_amount,COALESCE(SUM(pay.amount),0) AS paid_total FROM deals d LEFT JOIN payments pay USING(deal_id) GROUP BY d.deal_id;


-- Q27: Агент өнімділігі мен комиссиясы.
SELECT ag.agent_id,ag.first_name,COUNT(DISTINCT d.deal_id) deals_count,COALESCE(SUM(c.commission_amount),0) commission_total FROM agents ag LEFT JOIN deals d USING(agent_id) LEFT JOIN commissions c USING(deal_id) GROUP BY ag.agent_id;


-- Q28: Ішкі сұраныс: аяқталған мәмілесі бар сатып алушылар.
SELECT buyer_id,first_name,last_name FROM buyers WHERE buyer_id IN (SELECT buyer_id FROM deals WHERE deal_status='COMPLETED');


-- Q29: EXISTS: белсенді хабарландыруы бар объектілер.
SELECT p.property_id,p.title FROM properties p WHERE EXISTS (SELECT 1 FROM listings l WHERE l.property_id=p.property_id AND l.listing_status='ACTIVE');


-- Q30: UNION арқылы қалаларды біріктіру.
SELECT city FROM property_addresses WHERE city IN ('Almaty','Astana') UNION SELECT city FROM branches WHERE city IN ('Almaty','Astana') ORDER BY city;


-- Q31: CASE: баға сегменттері.
SELECT listing_id,asking_price,CASE WHEN asking_price<20000000 THEN 'Budget' WHEN asking_price<60000000 THEN 'Standard' ELSE 'Premium' END AS price_segment FROM listings;


-- Q32: CASE: мәміле мәртебесін түсіндіру.
SELECT deal_id,deal_status,CASE deal_status WHEN 'COMPLETED' THEN 'Closed' WHEN 'PENDING' THEN 'In progress' ELSE 'Cancelled' END AS status_label FROM deals;


-- Q33: CASE: агент рейтингін санаттау.
SELECT agent_id,rating,CASE WHEN rating>=4.7 THEN 'Excellent' WHEN rating>=4.2 THEN 'Good' ELSE 'Needs coaching' END AS agent_level FROM agents;


-- Q34: CASE: төленген соманы есептеу.
SELECT payment_id,amount,CASE WHEN payment_status='PAID' THEN amount ELSE 0 END AS recognized_amount FROM payments;


-- Q35: UPDATE 1: белсенді агенттердің рейтингін түзету.
UPDATE agents SET rating=LEAST(5.00,rating+0.05) WHERE agent_id IN (SELECT agent_id FROM deals WHERE deal_status='COMPLETED' GROUP BY agent_id HAVING COUNT(*)>=5);


-- Q36: UPDATE 2: мерзімі өткен хабарландыруларды жаңарту.
UPDATE listings SET listing_status='EXPIRED' WHERE listing_status='ACTIVE' AND expires_on < CURRENT_DATE;


-- Q37: DELETE: ескі жарияланбаған пікірлерді тазалау.
DELETE FROM reviews WHERE is_published=FALSE AND review_date < CURRENT_DATE-INTERVAL '2 years';


-- Q38: ALTER 1: байланыс тәсілі бағанын қосу.
ALTER TABLE buyers ADD COLUMN preferred_contact VARCHAR(20) DEFAULT 'EMAIL';


-- Q39: ALTER 2: бағанға NOT NULL орнату (Q38 кейін).
ALTER TABLE buyers ALTER COLUMN preferred_contact SET NOT NULL;


-- Q40: DROP: уақытша демонстрациялық кестені жою.
CREATE TEMP TABLE query_demo AS SELECT listing_id,asking_price FROM listings WHERE listing_status='ACTIVE'; DROP TABLE query_demo;


-- Q41: Бизнес-талдау: қала бойынша шаршы метрдің орташа бағасы.
SELECT pa.city,ROUND(AVG(l.asking_price/NULLIF(p.area_sqm,0)),2) AS avg_price_per_sqm FROM listings l JOIN properties p USING(property_id) JOIN property_addresses pa USING(property_id) WHERE l.listing_type='SALE' GROUP BY pa.city ORDER BY avg_price_per_sqm DESC;


-- Q42: Бизнес-талдау: ең өнімді риелторлар.
SELECT a.agent_id,a.first_name,a.last_name,COUNT(d.deal_id) AS completed_deals,SUM(d.deal_amount) AS sales_volume FROM agents a JOIN deals d USING(agent_id) WHERE d.deal_status='COMPLETED' GROUP BY a.agent_id HAVING COUNT(d.deal_id)>=3 ORDER BY sales_volume DESC;


-- Q43: Бизнес-талдау: нарықта 90 күннен ұзақ тұрған объектілер.
SELECT l.listing_id,p.title,CURRENT_DATE-l.listed_on AS days_on_market,l.asking_price FROM listings l JOIN properties p USING(property_id) WHERE l.listing_status='ACTIVE' AND l.listed_on<CURRENT_DATE-INTERVAL '90 days' ORDER BY days_on_market DESC;


-- Q44: Бизнес-талдау: айлық мәміле динамикасы.
SELECT DATE_TRUNC('month',deal_date)::date AS month,COUNT(*) AS deals_count,SUM(deal_amount) AS turnover FROM deals WHERE deal_status='COMPLETED' GROUP BY 1 ORDER BY 1;


-- Q45: Бизнес-талдау: филиалдар тиімділігі.
SELECT br.city,COUNT(d.deal_id) AS deals_count,ROUND(AVG(d.deal_amount),2) AS avg_deal_value FROM branches br JOIN agents a USING(branch_id) LEFT JOIN deals d ON d.agent_id=a.agent_id AND d.deal_status='COMPLETED' GROUP BY br.city ORDER BY deals_count DESC;


-- Q46: Қарызы бар мәмілелер.
SELECT d.deal_id,d.deal_amount,COALESCE(SUM(p.amount) FILTER(WHERE p.payment_status='PAID'),0) AS paid_amount,d.deal_amount-COALESCE(SUM(p.amount) FILTER(WHERE p.payment_status='PAID'),0) AS balance_due FROM deals d LEFT JOIN payments p USING(deal_id) GROUP BY d.deal_id HAVING d.deal_amount>COALESCE(SUM(p.amount) FILTER(WHERE p.payment_status='PAID'),0);


-- Q47: Мүлік түрлері бойынша мәміле статистикасы.
SELECT pt.type_name,COUNT(d.deal_id) AS deals,ROUND(AVG(d.deal_amount),2) AS avg_amount FROM deals d JOIN listings l USING(listing_id) JOIN properties p USING(property_id) JOIN property_types pt USING(property_type_id) WHERE d.deal_status='COMPLETED' GROUP BY pt.type_name ORDER BY deals DESC;


-- Q48: Агенттердің клиент пікірлері бойынша рейтингі.
SELECT ag.agent_id,ag.first_name,ROUND(AVG(r.rating),2) AS avg_review,COUNT(r.review_id) AS review_count FROM agents ag LEFT JOIN reviews r USING(agent_id) GROUP BY ag.agent_id HAVING COUNT(r.review_id)>=2 ORDER BY avg_review DESC;


-- Q49: Қарау кездесулері ең көп объектілер.
SELECT l.listing_id,p.title,COUNT(v.appointment_id) AS viewings,COUNT(*) FILTER(WHERE v.appointment_status='COMPLETED') AS completed_viewings FROM listings l JOIN properties p USING(property_id) LEFT JOIN viewing_appointments v USING(listing_id) GROUP BY l.listing_id,p.title ORDER BY viewings DESC LIMIT 20;


-- Q50: Бизнес-талдау: комиссиясы ең жоғары мәмілелер.
SELECT d.deal_id,d.deal_date,d.deal_amount,c.commission_rate,c.commission_amount,c.paid_status FROM deals d JOIN commissions c USING(deal_id) WHERE d.deal_status='COMPLETED' ORDER BY c.commission_amount DESC LIMIT 20;
