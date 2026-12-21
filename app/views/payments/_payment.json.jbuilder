json.extract!(payment, :id, :date, :status, :person_id, :session_id, :description, :amount, :created_at, :updated_at)
json.url(payment_url(payment, format: :json))
