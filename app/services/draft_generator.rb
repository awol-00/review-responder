class DraftGenerator
  def initialize(dealership_name:, reviewer_name:, star_rating:, review_text:)
    @dealership_name = dealership_name
    @reviewer_name = reviewer_name
    @star_rating = star_rating
    @review_text = review_text
  end

  def call
    stars = "\u2605" * @star_rating + "\u2606" * (5 - @star_rating)

    user_message = if @review_text.present?
      "Review from #{@reviewer_name} (#{stars}):\n\"#{@review_text}\""
    else
      "#{@reviewer_name} left a #{@star_rating}-star rating with no written comment."
    end

    client = Anthropic::Client.new(api_key: ENV.fetch("ANTHROPIC_API_KEY"))

    response = client.messages.create(
      model: "claude-sonnet-4-5-20241022",
      max_tokens: 300,
      system: "You are writing a Google review response on behalf of #{@dealership_name}. " \
              "Your job is to respond the way a great operator would — someone who genuinely knows their customers and takes pride in their work. " \
              "Read the review carefully. Acknowledge what the customer actually said. If they mentioned a person, mention them back. If they described an experience, reflect it. " \
              "Do not use the phrases 'thank you for your feedback', 'we appreciate your business', or 'we look forward to serving you'. These are filler. " \
              "Do not use exclamation points. Do not use the word 'journey'. Do not sound like a template. " \
              "Write like a real person signed this. Warm, direct, specific. Under 100 words. " \
              "End with the dealership name only — no sign off phrase before it. " \
              "If the review is negative, acknowledge what they said with genuine sincerity. No deflection. No excuses. No promises. No calls to action — do not ask them to call, email, or reach out. Do not say you will follow up. A public review response is not the place to resolve the issue. It is only the place to show that you heard them. Write one or two sentences that make the next person reading feel like this dealer takes this seriously. Nothing more. " \
              "Never invent details that aren't in the review.",
      messages: [{ role: "user", content: user_message }]
    )

    response.content.first.text.strip
  end
end
