-- Напишите загрузку Заказчики.json в customers. При необходимости повторите шаблон дня 2.


INSERT INTO public.customers
SELECT * FROM json_populate_recordset(
    NULL::public.customers,
    $json$
    [
      {"id":"000000001","name":"ООО «Практика»","inn":"","address":"Учебный адрес","phone":"+79000000701"},
      {"id":"000000002","name":"ИП Новикова","inn":"","address":"Учебный адрес","phone":"+79000000702"},
      {"id":"000000003","name":"ООО «Форма»","inn":"","address":"Учебный адрес","phone":"+79000000703"}
    ]
    $json$::json
);

UPDATE customers SET inn = NULL WHERE inn = '';

SELECT * FROM public.customers ORDER BY id;
