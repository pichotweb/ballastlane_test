import { useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { useAuth } from '../../contexts/AuthContext'
import { Button } from '../../components/Button'
import { FormField, Input } from '../../components/FormField'
import { ErrorMessage } from '../../components/ErrorMessage'

export function RegisterPage() {
  const [form, setForm] = useState({ email: '', password: '', passwordConfirmation: '' })
  const [error, setError] = useState(null)
  const [loading, setLoading] = useState(false)
  const { register } = useAuth()
  const navigate = useNavigate()

  function handleChange(field) {
    return (event) => setForm((prev) => ({ ...prev, [field]: event.target.value }))
  }

  async function handleSubmit(event) {
    event.preventDefault()
    setError(null)

    if (form.password !== form.passwordConfirmation) {
      setError('Passwords do not match')
      return
    }

    setLoading(true)
    try {
      await register(form.email, form.password, form.passwordConfirmation)
      navigate('/dashboard')
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 flex items-center justify-center px-4">
      <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-8 w-full max-w-md">
        <h1 className="text-2xl font-semibold text-gray-900 mb-6">Create an account</h1>

        <form onSubmit={handleSubmit} className="flex flex-col gap-4">
          <ErrorMessage message={error} />

          <FormField label="Email" id="email">
            <Input
              id="email"
              type="email"
              value={form.email}
              onChange={handleChange('email')}
              required
              autoFocus
              placeholder="you@example.com"
            />
          </FormField>

          <FormField label="Password" id="password">
            <Input
              id="password"
              type="password"
              value={form.password}
              onChange={handleChange('password')}
              required
              placeholder="••••••••"
            />
          </FormField>

          <FormField label="Confirm Password" id="passwordConfirmation">
            <Input
              id="passwordConfirmation"
              type="password"
              value={form.passwordConfirmation}
              onChange={handleChange('passwordConfirmation')}
              required
              placeholder="••••••••"
            />
          </FormField>

          <Button type="submit" disabled={loading} className="mt-2 w-full">
            {loading ? 'Creating account...' : 'Create account'}
          </Button>
        </form>

        <p className="mt-4 text-sm text-center text-gray-600">
          Already have an account?{' '}
          <Link to="/login" className="text-blue-600 hover:underline">
            Sign in
          </Link>
        </p>
      </div>
    </div>
  )
}
