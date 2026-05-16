const variants = {
  primary: 'bg-blue-600 hover:bg-blue-700 text-white',
  danger: 'bg-red-600 hover:bg-red-700 text-white',
  secondary: 'bg-gray-100 hover:bg-gray-200 text-gray-700',
  ghost: 'text-blue-600 hover:underline',
}

export function Button({ children, variant = 'primary', disabled, className = '', ...props }) {
  return (
    <button
      disabled={disabled}
      className={`
        inline-flex items-center justify-center px-4 py-2 text-sm font-medium rounded-lg
        transition-colors cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed
        ${variants[variant]} ${className}
      `}
      {...props}
    >
      {children}
    </button>
  )
}
